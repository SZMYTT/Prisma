# systemOS/grid/worker.py
import asyncio
import json
import logging
import os
from datetime import datetime
from pathlib import Path
import asyncpg
import httpx
from dotenv import load_dotenv

from systemOS.llm import complete, unload_model
from systemOS.grid.capabilities import build_capabilities, model_for_task
from systemOS.mcp.notify import notify_error

logger = logging.getLogger(__name__)

# Preemption state flags
_preempt_flag: asyncio.Event = asyncio.Event()
_preempt_hw:   str = ""
_current_caps: list[str] = []
node_id:       str = ""
node_ollama:   str = ""


async def claim_task(conn: asyncpg.Connection, caps: list[str]) -> asyncpg.Record | None:
    """Atomic claim: PENDING → LOCKED. Returns claimed task row or None."""
    return await conn.fetchrow(
        """
        WITH target AS (
            SELECT id FROM grid.grid_tasks
            WHERE status = 'PENDING'::grid.task_status
              AND hardware_req = ANY($1::text[])
              AND NOT EXISTS (
                  SELECT 1 FROM unnest(dependencies) AS dep_id
                  WHERE EXISTS (
                      SELECT 1 FROM grid.grid_tasks
                      WHERE id = dep_id AND status != 'COMPLETED'::grid.task_status
                  )
              )
            ORDER BY priority DESC, created_at ASC
            LIMIT 1
            FOR UPDATE SKIP LOCKED
        )
        UPDATE grid.grid_tasks
        SET status = 'LOCKED'::grid.task_status, node_id = $2, updated_at = NOW()
        FROM target WHERE grid.grid_tasks.id = target.id
        RETURNING grid.grid_tasks.*
        """,
        caps, node_id,
    )


async def execute_task(task: asyncpg.Record, pool: asyncpg.Pool) -> None:
    """Claims task execution: LOCKED → RUNNING → COMPLETED | FAILED."""
    async with pool.acquire() as conn:
        await conn.execute(
            "UPDATE grid.grid_tasks SET status = 'RUNNING'::grid.task_status WHERE id = $1",
            task["id"],
        )
    logger.info("[GTQ] Executing task %s...", task["id"])
    try:
        target_model = task["target_model"] or model_for_task(task["hardware_req"])
        if not target_model:
            raise ValueError(f"No target model found matching hardware requirement: {task['hardware_req']}")
            
        payload = task["payload"]
        if isinstance(payload, str):
            payload = json.loads(payload)
            
        steps = payload.get("steps", [payload])
        result = ""
        
        for step_idx, step in enumerate(steps):
            # Check preemption flag before executing step
            if _preempt_flag.is_set():
                _save_checkpoint(task, step_idx, target_model)
                logger.warning("[GTQ] Preemption requested for %s. Freeing VRAM...", target_model)
                await unload_model(target_model, keep_alive=0)
                _preempt_flag.clear()
                
                async with pool.acquire() as conn:
                    await conn.execute(
                        "UPDATE grid.grid_tasks "
                        "SET status = 'PENDING'::grid.task_status, node_id = NULL, updated_at = NOW() WHERE id = $1",
                        task["id"],
                    )
                logger.warning("[GTQ] Preempted task %s at step %d successfully rescheduled back to PENDING.", task["id"], step_idx)
                return

            messages = step.get("messages", [{"role": "user", "content": step.get("prompt", "")}])
            
            # Context-safe completion execution
            result = await complete(
                messages=messages, 
                model=target_model,
                num_ctx=step.get("num_ctx"),
                keep_alive=-1  # Keep warm during sequential steps
            )

        async with pool.acquire() as conn:
            await conn.execute(
                "UPDATE grid.grid_tasks "
                "SET status = 'COMPLETED'::grid.task_status, results = $2::jsonb, updated_at = NOW() WHERE id = $1",
                task["id"], json.dumps({"output": result}),
            )
        logger.info("[GTQ] Task %s completed successfully.", task["id"])

    except Exception as exc:
        logger.error("[GTQ] Task %s failed: %s", task["id"], exc)
        async with pool.acquire() as conn:
            await conn.execute(
                "UPDATE grid.grid_tasks "
                "SET status = 'FAILED'::grid.task_status, error_log = $2, updated_at = NOW() WHERE id = $1",
                task["id"], str(exc),
            )
        # Push error alerts to Discord / ntfy channels
        try:
            await notify_error(f"GTQ Task {task['id']} FAILED: {exc}")
        except Exception as e:
            logger.error("Failed to trigger notify_error: %s", e)


def _save_checkpoint(task: asyncpg.Record, completed_steps: int, model: str) -> None:
    """Persists JSON checkpoint using identical structure as codingOS/overnight.py."""
    payload = task["payload"]
    if isinstance(payload, str):
        payload = json.loads(payload)
        
    workspace = payload.get("workspace", "/tmp")
    checkpoint_path = Path(workspace) / ".overnight_checkpoint.json"
    try:
        checkpoint_path.write_text(json.dumps({
            "task_id":         str(task["id"]),
            "completed_steps": completed_steps,
            "model":           model,
            "saved_at":        datetime.utcnow().isoformat(),
        }))
        logger.info("[GTQ] Preemption checkpoint saved to %s", checkpoint_path)
    except Exception as e:
        logger.error("Failed to write preemption checkpoint file: %s", e)


def _override_handler(conn, pid, channel, payload: str) -> None:
    global _preempt_hw
    if payload.startswith("GLOBAL_BATCH_OVERRIDE:"):
        hw = payload.split(":", 1)[1]
        if hw in _current_caps:
            _preempt_hw = hw
            _preempt_flag.set()
            logger.warning("[GTQ] GLOBAL_BATCH_OVERRIDE signal caught for hardware capability: %s", hw)


async def listen_for_overrides(pool: asyncpg.Pool) -> None:
    """Background listener for override signals."""
    try:
        async with pool.acquire() as conn:
            await conn.add_listener("override_channel", _override_handler)
            while True:
                await asyncio.sleep(1)
    except Exception as e:
        logger.error("[GTQ] Override listener failed: %s", e)


async def register_node(hub_url: str) -> None:
    """Pings central hub to register capability matrix and OLLAMA URL."""
    caps = build_capabilities()
    async with httpx.AsyncClient(timeout=10.0) as client:
        await client.post(f"{hub_url}/api/nodes/ping", json={
            "node_id":      node_id,
            "ollama_url":   node_ollama,
            "capabilities": caps,
        })
    logger.info("[GTQ] Registered node '%s' with capabilities %s", node_id, caps)


async def _reset_stale_tasks(pool: asyncpg.Pool) -> None:
    """Startup failover cleanup: resets locked/running tasks from past crashed sessions."""
    async with pool.acquire() as conn:
        result = await conn.execute(
            """
            UPDATE grid.grid_tasks 
            SET status = 'PENDING'::grid.task_status, node_id = NULL, updated_at = NOW() 
            WHERE status IN ('LOCKED'::grid.task_status, 'RUNNING'::grid.task_status) 
              AND node_id = $1
            """,
            node_id
        )
        if result != "UPDATE 0":
            logger.warning("[GTQ] Startup clean: %s stale locked tasks reset back to PENDING", result.split()[-1])


async def worker_loop(pool: asyncpg.Pool, caps: list[str]) -> None:
    wake_event = asyncio.Event()
    
    # Start the parallel override observer
    asyncio.create_task(listen_for_overrides(pool))

    async with pool.acquire() as listen_conn:
        await listen_conn.add_listener("task_channel", lambda *_: wake_event.set())
        
        # Check immediately on start for existing jobs
        wake_event.set()
        
        while True:
            await wake_event.wait()
            wake_event.clear()
            
            async with pool.acquire() as work_conn:
                task = await claim_task(work_conn, caps)
            
            if task:
                await execute_task(task, pool)
                # Set wake event to check if there are more tasks waiting in the queue
                wake_event.set()


async def main() -> None:
    global node_id, node_ollama, _current_caps
    
    grid_env_path = Path(__file__).parent / ".env"
    if grid_env_path.exists():
        load_dotenv(grid_env_path)
    else:
        load_dotenv(Path(__file__).parent.parent / ".env")

    node_id      = os.environ.get("NODE_ID", "mac_studio_64gb")
    node_ollama  = os.environ.get("NODE_OLLAMA_URL", "http://localhost:11434")
    hub_url      = os.environ.get("HUB_URL", "http://localhost:8600")
    database_url = os.environ.get("DATABASE_URL", "postgresql://daniel:choose_something_strong@localhost:5433/systemos")

    # Set process-wide OLLAMA_URL so standard complete() routes to it automatically
    os.environ["OLLAMA_URL"] = node_ollama

    pool = await asyncpg.create_pool(dsn=database_url, min_size=1, max_size=3)
    await _reset_stale_tasks(pool)

    _current_caps = build_capabilities()
    await register_node(hub_url)

    logger.info("[GTQ] Worker daemon '%s' active and polling — caps=%s", node_id, _current_caps)
    await worker_loop(pool, _current_caps)


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s")
    asyncio.run(main())
