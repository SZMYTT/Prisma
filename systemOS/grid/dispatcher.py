# systemOS/grid/dispatcher.py
import asyncio
import collections
import logging
import os
import datetime
import asyncpg
from apscheduler.schedulers.asyncio import AsyncIOScheduler

logger = logging.getLogger(__name__)
BURST_THRESHOLD = int(os.getenv("GTQ_BURST_THRESHOLD", "25"))
BURST_HW_REQS   = {"gpu_diffusion"}

# In-memory override counter; rollup_grid_analytics reads and resets it each hour.
_daily_burst_overrides: dict[str, int] = collections.defaultdict(int)


async def check_burst_conditions(pool: asyncpg.Pool) -> None:
    """Every 60s — fires GLOBAL_BATCH_OVERRIDE when image gen queue exceeds threshold."""
    try:
        async with pool.acquire() as conn:
            rows = await conn.fetch(
                "SELECT hardware_req, COUNT(*) AS depth FROM grid.grid_tasks "
                "WHERE status = 'PENDING'::grid.task_status GROUP BY hardware_req HAVING COUNT(*) > $1",
                BURST_THRESHOLD,
            )
            for row in rows:
                if row["hardware_req"] in BURST_HW_REQS:
                    logger.warning("[GTQ] Burst: hw=%s depth=%d — issuing override", row["hardware_req"], row["depth"])
                    await conn.execute(
                        "SELECT pg_notify('override_channel', $1)",
                        f"GLOBAL_BATCH_OVERRIDE:{row['hardware_req']}",
                    )
                    _daily_burst_overrides[row["hardware_req"]] += 1
    except Exception as e:
        logger.error("[GTQ] Burst checking job failed: %s", e)


async def prune_stale_nodes_and_tasks(pool: asyncpg.Pool) -> None:
    """
    Every 60s — Distributed Failover Guard.
    Marks nodes offline if they haven't pinged in 5 minutes, and re-queues their tasks
    (LOCKED/RUNNING) back to PENDING so they aren't stranded indefinitely on node death.
    """
    try:
        async with pool.acquire() as conn:
            # Mark stale nodes as OFFLINE
            stale_nodes_updated = await conn.execute(
                "UPDATE grid.nodes SET current_status = 'OFFLINE'::grid.node_status "
                "WHERE last_ping < NOW() - INTERVAL '5 minutes' AND current_status != 'OFFLINE'::grid.node_status"
            )
            # Re-queue locked/running tasks assigned to OFFLINE nodes
            requeued_tasks = await conn.execute(
                "UPDATE grid.grid_tasks SET status = 'PENDING'::grid.task_status, node_id = NULL "
                "WHERE status IN ('LOCKED'::grid.task_status, 'RUNNING'::grid.task_status) "
                "AND node_id IN (SELECT id FROM grid.nodes WHERE current_status = 'OFFLINE'::grid.node_status)"
            )
            
            # Extract number of updates for clean logs
            if "UPDATE 0" not in stale_nodes_updated:
                logger.warning("[GTQ] Pruned stale nodes: %s", stale_nodes_updated)
            if "UPDATE 0" not in requeued_tasks:
                logger.warning("[GTQ] Requeued stranded tasks from offline nodes: %s", requeued_tasks)
    except Exception as e:
        logger.error("[GTQ] Stale node pruning job failed: %s", e)


async def age_priorities(pool: asyncpg.Pool) -> None:
    """Every 15m — increments priority for PENDING tasks older than 12h (prevents starvation)."""
    try:
        async with pool.acquire() as conn:
            result = await conn.execute(
                "UPDATE grid.grid_tasks SET priority = LEAST(priority + 1, 100) "
                "WHERE status = 'PENDING'::grid.task_status AND age(NOW(), created_at) > INTERVAL '12 hours'"
            )
            logger.info("[GTQ] Priority aging applied: %s", result)
    except Exception as e:
        logger.error("[GTQ] Priority aging job failed: %s", e)


async def rollup_grid_analytics(pool: asyncpg.Pool) -> None:
    """
    Every 60m — aggregates grid throughput into grid.grid_analytics AND
    bridges into workspace_analytics (existing table from schema_core.sql)
    so existing dashboards pick up grid stats without modification.
    """
    try:
        today = datetime.date.today()
        async with pool.acquire() as conn:
            rows = await conn.fetch(
                """
                SELECT hardware_req,
                       COUNT(*) FILTER (WHERE status = 'COMPLETED'::grid.task_status) AS completed,
                       COUNT(*) FILTER (WHERE status = 'FAILED'::grid.task_status)    AS failed,
                       AVG(EXTRACT(EPOCH FROM (updated_at - created_at)) * 1000)::INT AS avg_ms
                FROM grid.grid_tasks
                WHERE DATE(updated_at) = $1
                GROUP BY hardware_req
                """,
                today,
            )
            for row in rows:
                burst_count = _daily_burst_overrides.get(row["hardware_req"], 0)
                await conn.execute(
                    """
                    INSERT INTO grid.grid_analytics
                        (period_start, period_end, hardware_req, tasks_completed, tasks_failed, avg_duration_ms, burst_overrides)
                    VALUES ($1, $1, $2, $3, $4, $5, $6)
                    ON CONFLICT (period_start, hardware_req) DO UPDATE SET
                        tasks_completed = EXCLUDED.tasks_completed,
                        tasks_failed    = EXCLUDED.tasks_failed,
                        avg_duration_ms = EXCLUDED.avg_duration_ms,
                        burst_overrides = grid.grid_analytics.burst_overrides + EXCLUDED.burst_overrides,
                        updated_at      = NOW()
                    """,
                    today, row["hardware_req"], row["completed"], row["failed"], row["avg_ms"], burst_count,
                )

                # Bridge to existing workspace_analytics table (schema_core.sql)
                module_key = f"grid:{row['hardware_req']}"
                table_exists = await conn.fetchval(
                    "SELECT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'workspace_analytics')"
                )
                if table_exists:
                    await conn.execute(
                        """
                        INSERT INTO workspace_analytics
                            (workspace, period_start, period_end, tasks_requested, tasks_approved, tasks_failed, by_module)
                        VALUES ('grid', $1, $1, $2, $2, $3,
                                jsonb_build_object($4, jsonb_build_object('completed',$2,'failed',$3,'avg_ms',$5)))
                        ON CONFLICT (workspace, period_start) DO UPDATE SET
                            tasks_requested = workspace_analytics.tasks_requested + EXCLUDED.tasks_requested,
                            tasks_failed    = workspace_analytics.tasks_failed + EXCLUDED.tasks_failed,
                            by_module       = workspace_analytics.by_module || EXCLUDED.by_module,
                            updated_at      = NOW()
                        """,
                        today, row["completed"], row["failed"], module_key, row["avg_ms"],
                    )
            # Reset after persisting — avoids double-counting on next rollup
            _daily_burst_overrides.clear()
    except Exception as e:
        logger.error("[GTQ] Analytics rollup job failed: %s", e)


def start_dispatcher(pool: asyncpg.Pool) -> AsyncIOScheduler:
    scheduler = AsyncIOScheduler()
    scheduler.add_job(check_burst_conditions,       "interval", seconds=60,  args=[pool], id="burst_drain")
    scheduler.add_job(prune_stale_nodes_and_tasks,  "interval", seconds=60,  args=[pool], id="stale_node_pruning")
    scheduler.add_job(age_priorities,               "interval", minutes=15,  args=[pool], id="priority_aging")
    scheduler.add_job(rollup_grid_analytics,         "interval", minutes=60,  args=[pool], id="analytics_rollup")
    scheduler.start()
    logger.info("[GTQ] AsyncIO Scheduler dispatcher started successfully with 4 jobs.")
    return scheduler
