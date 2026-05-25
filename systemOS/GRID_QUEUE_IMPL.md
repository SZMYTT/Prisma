# GTQ Implementation Guide

**Companion to `systemOS/GRID_QUEUE_SPEC.md`**
This guide is written for a coder LLM (Qwen-32B / Gemma-31B). Read `GRID_QUEUE_SPEC.md` first for the architectural overview, then follow the phases below exactly. Every instruction here is self-contained and references real files in the codebase.

---

## 1. Spec Rating: 6.5 / 10

### Strengths

1. **Atomic claim SQL is production-grade.** The `FOR UPDATE SKIP LOCKED` CTE with the inline dependency guard (`NOT EXISTS ... unnest(dependencies)`) is correct and avoids a second round-trip. Keep it verbatim.

2. **Layered feature design.** KV cache preemption, `LISTEN/NOTIFY`, and priority aging are described with enough operational detail to implement directly — not hand-wavy placeholders. Each feature stands independently.

3. **Phase structure enables isolated testing.** Phases 1–4 map onto separable test checkpoints. The hub (Phase 2) and worker (Phase 3) can be tested independently with mock HTTP calls before integration.

### Gaps

1. **Schema namespace conflict.** The spec introduces `CREATE SCHEMA IF NOT EXISTS core;` with `core.grid_tasks`, but `systemOS/db/schema_core.sql` uses flat unqualified table names (`CREATE TABLE IF NOT EXISTS tasks`). These will collide at migration time depending on `search_path`. **Fix:** use schema `grid` (not `core`) for all new tables. This guide uses `grid.*` throughout.

2. **No worker capability auto-discovery.** The spec shows `capabilities: ["llm_31b", "gpu_diffusion"]` hardcoded on node registration. There is no specification of where those strings come from or how they stay in sync with `systemOS/config/models.py`. This guide adds `systemOS/grid/capabilities.py` as the single source of truth.

3. **No task deduplication.** The spec's enqueue path will happily insert the same payload twice (webhook retry, double-click). This guide adds a `payload_hash` generated column and a partial unique index.

---

## 2. Improvement 1 — Worker Capability Auto-Discovery

**Problem:** `nodes.capabilities` is a hardcoded JSONB array with no tie to `config/models.py`. Adding a model means updating two places and risks split-brain.

**Solution:** New file `systemOS/grid/capabilities.py`. Workers derive their capability list from `NODE_VRAM_GB` (env var) at startup and POST it on every ping. Zero code changes to add a new machine.

```python
# systemOS/grid/capabilities.py
"""
Maps config/models.py MODELS keys → hardware_req tags used in grid_tasks.hardware_req.
Workers call build_capabilities() at startup to auto-derive their capability set.
"""
import os
from systemOS.config.models import MODELS

VRAM_REQUIREMENTS: dict[str, float] = {
    "llm_31b":       34.0,   # gemma4:31b-it-q8_0  (33.8 GB)
    "llm_26b":       18.5,   # gemma4:26b / nnl fine-tunes (18.0 GB)
    "llm_8b":        10.0,   # gemma4:latest auditor (9.6 GB)
    "llm_code_32b":  20.5,   # nnl-coder:latest (19.9 GB)
    "gpu_diffusion":  8.0,   # FLUX-schnell minimum VRAM
    "cpu_only":       0.0,   # embed, fast classification tasks
}

# Maps MODELS dict keys (config/models.py) → hardware_req tags
MODEL_KEY_TO_HW_REQ: dict[str, str] = {
    "architect":    "llm_31b",
    "researcher":   "llm_31b",
    "orchestrator": "llm_31b",
    "mapmaker":     "llm_31b",
    "content":      "llm_26b",
    "finance":      "llm_26b",
    "legal":        "llm_26b",
    "precise":      "llm_26b",
    "refiner":      "llm_26b",
    "fast":         "llm_26b",
    "coder":        "llm_code_32b",
    "auditor":      "llm_8b",
    "vision":       "llm_8b",
    "embed":        "cpu_only",
}


def get_node_vram_gb() -> float:
    """Read NODE_VRAM_GB from .env. Returns 0.0 (cpu_only) if unset."""
    try:
        return float(os.getenv("NODE_VRAM_GB", "0"))
    except ValueError:
        return 0.0


def build_capabilities(vram_gb: float | None = None) -> list[str]:
    """
    Return hardware_req tags this node can serve, derived from available VRAM.
    Always includes 'cpu_only'. On a 64 GB node returns all tags.

    Usage in worker.py:
        from systemOS.grid.capabilities import build_capabilities
        caps = build_capabilities()  # reads NODE_VRAM_GB from .env
    """
    if vram_gb is None:
        vram_gb = get_node_vram_gb()
    return sorted(tag for tag, req_gb in VRAM_REQUIREMENTS.items() if req_gb <= vram_gb)


def model_for_task(hardware_req: str) -> str | None:
    """Reverse lookup: hardware_req → Ollama model name (first matching MODELS entry)."""
    for model_key, hw_tag in MODEL_KEY_TO_HW_REQ.items():
        if hw_tag == hardware_req:
            cfg = MODELS.get(model_key)
            if cfg:
                return cfg["model"]
    return None
```

**Worker ping registration (in `systemOS/grid/worker.py`):**
```python
from systemOS.grid.capabilities import build_capabilities

async def register_node(hub_url: str, node_id: str, ollama_url: str) -> None:
    caps = build_capabilities()  # derived from NODE_VRAM_GB in .env
    async with httpx.AsyncClient(timeout=10.0) as client:
        await client.post(f"{hub_url}/api/nodes/ping", json={
            "node_id":      node_id,
            "ollama_url":   ollama_url,
            "capabilities": caps,
        })
```

---

## 3. Improvement 2 — Payload Deduplication

**Problem:** Enqueuing the same task twice (webhook retry, double-click) creates two tasks with identical payloads. Both run, wasting model time.

**Solution:** `payload_hash` generated column + partial unique index. Enqueue endpoint checks before INSERT.

### SQL (add to `grid.grid_tasks` in `systemOS/grid/schema.sql`)
```sql
-- Generated column — NEVER include in INSERT statements
payload_hash TEXT GENERATED ALWAYS AS (md5(payload::text)) STORED,

-- One active task per payload hash; allows multiple FAILED/COMPLETED for same hash
CREATE UNIQUE INDEX IF NOT EXISTS idx_grid_tasks_dedup
    ON grid.grid_tasks (payload_hash)
    WHERE status IN ('PENDING', 'RUNNING', 'LOCKED');
```

### FastAPI enqueue endpoint (in `systemOS/grid/hub.py`)
```python
import hashlib, json
from uuid import UUID
from pydantic import BaseModel

class EnqueueRequest(BaseModel):
    project_id:   UUID
    hardware_req: str
    priority:     int = 50
    payload:      dict
    dependencies: list[UUID] = []
    target_model: str | None = None

@app.post("/api/tasks/enqueue", status_code=201)
async def enqueue_task(req: EnqueueRequest, conn=Depends(db.get_db_conn)):
    # Normalize dictionary to string for deterministic insertion
    canonical = json.dumps(req.payload, sort_keys=True, ensure_ascii=False)

    # CRITICAL: Use Postgres native JSONB equivalence comparison (= $2::jsonb) for lookup.
    # This ignores Python vs. Postgres string serialization mismatches (spacing, ordering, spacing around colons) 
    # and guarantees perfectly safe deduplication queries at the DB layer.
    existing = await conn.fetchrow(
        "SELECT id, status FROM grid.grid_tasks "
        "WHERE project_id = $1 AND payload = $2::jsonb AND status IN ('PENDING','RUNNING','LOCKED') LIMIT 1",
        req.project_id,
        canonical,
    )
    if existing:
        return {"task_id": str(existing["id"]), "deduplicated": True, "status": existing["status"]}

    row = await conn.fetchrow(
        """
        INSERT INTO grid.grid_tasks
            (project_id, hardware_req, priority, payload, dependencies, target_model)
        VALUES ($1, $2, $3, $4::jsonb, $5, $6)
        RETURNING id
        """,
        req.project_id, req.hardware_req, req.priority,
        canonical,
        [str(d) for d in req.dependencies],
        req.target_model,
    )
    # NOTIFY fires automatically via the insert trigger (see schema.sql)
    return {"task_id": str(row["id"]), "deduplicated": False, "status": "PENDING"}
```

---

## 4. Extension 1 — Cross-Node Model Federation

**Context:** `systemOS/llm.py` already reads `LOCAL_LLM_URL` / `OLLAMA_URL` from env at call time. `config/models.py` stores `ollama_url` per model. The grid routes inference to each node's local Ollama by storing and passing the node's URL.

**Design:**

Add `ollama_url` to `grid.nodes`:
```sql
ollama_url TEXT NOT NULL DEFAULT 'http://localhost:11434',
```

Worker reads `NODE_OLLAMA_URL` from `.env` and posts it on every ping (see `register_node` above).

When executing a task, the worker must route to its own Ollama. For concurrent coroutines, use a `ContextVar` to avoid mutating the process-global env:

```python
# In systemOS/grid/worker.py — concurrent-safe Ollama URL routing
import contextvars
_node_ollama_url: contextvars.ContextVar[str] = contextvars.ContextVar("ollama_url", default="")

# In execute_task(), set before calling complete():
token = _node_ollama_url.set(os.environ["NODE_OLLAMA_URL"])
try:
    result = await complete(messages=..., model=target_model)
finally:
    _node_ollama_url.reset(token)

# In llm.py, at the top of the Ollama URL resolver, add:
#   ctx_val = _node_ollama_url.get("")
#   if ctx_val: return ctx_val
# This gives per-coroutine URL routing without touching os.environ.
```

**Adding a new PC to the grid:**
1. Create `systemOS/grid/.env` on the new machine with `NODE_ID`, `NODE_VRAM_GB`, `NODE_OLLAMA_URL`, `DATABASE_URL`, `HUB_URL`
2. Copy `systemOS/deploy/grid-worker.service` and adjust `EnvironmentFile` path
3. `systemctl enable --now grid-worker`

No hub restarts, no code changes. The new node self-registers on first ping.

---

## 5. Extension 2 — APScheduler Burst Mode Drain

**Context:** `apscheduler==3.10.4` is already in `systemOS/requirements.txt`. When image-gen tasks build up a backlog while LLM nodes are busy, the dispatcher should preempt LLM work and switch capable nodes into batch mode.

### Dispatcher (`systemOS/grid/dispatcher.py`)
```python
import asyncio, logging, os, datetime
import asyncpg
from apscheduler.schedulers.asyncio import AsyncIOScheduler

logger = logging.getLogger(__name__)
BURST_THRESHOLD = int(os.getenv("GTQ_BURST_THRESHOLD", "25"))
BURST_HW_REQS   = {"gpu_diffusion"}


async def check_burst_conditions(pool: asyncpg.Pool) -> None:
    """Every 60s — fires GLOBAL_BATCH_OVERRIDE when image gen queue exceeds threshold."""
    async with pool.acquire() as conn:
        rows = await conn.fetch(
            "SELECT hardware_req, COUNT(*) AS depth FROM grid.grid_tasks "
            "WHERE status = 'PENDING' GROUP BY hardware_req HAVING COUNT(*) > $1",
            BURST_THRESHOLD,
        )
        for row in rows:
            if row["hardware_req"] in BURST_HW_REQS:
                logger.warning("[GTQ] Burst: hw=%s depth=%d — issuing override", row["hardware_req"], row["depth"])
                await conn.execute(
                    "SELECT pg_notify('override_channel', $1)",
                    f"GLOBAL_BATCH_OVERRIDE:{row['hardware_req']}",
                )


async def prune_stale_nodes_and_tasks(pool: asyncpg.Pool) -> None:
    """
    Every 60s — Distributed Failover Guard.
    Marks nodes offline if they haven't pinged in 5 minutes, and re-queues their tasks
    (LOCKED/RUNNING) back to PENDING so they aren't stranded indefinitely on node death.
    """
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


async def age_priorities(pool: asyncpg.Pool) -> None:
    """Every 15m — increments priority for PENDING tasks older than 12h (prevents starvation)."""
    async with pool.acquire() as conn:
        result = await conn.execute(
            "UPDATE grid.grid_tasks SET priority = LEAST(priority + 1, 100) "
            "WHERE status = 'PENDING' AND age(NOW(), created_at) > INTERVAL '12 hours'"
        )
        logger.info("[GTQ] Priority aging applied: %s", result)


async def rollup_grid_analytics(pool: asyncpg.Pool) -> None:
    """
    Every 60m — aggregates grid throughput into grid.grid_analytics AND
    bridges into workspace_analytics (existing table from schema_core.sql)
    so existing dashboards pick up grid stats without modification.
    """
    today = datetime.date.today()
    async with pool.acquire() as conn:
        rows = await conn.fetch(
            """
            SELECT hardware_req,
                   COUNT(*) FILTER (WHERE status = 'COMPLETED') AS completed,
                   COUNT(*) FILTER (WHERE status = 'FAILED')    AS failed,
                   AVG(EXTRACT(EPOCH FROM (updated_at - created_at)) * 1000)::INT AS avg_ms
            FROM grid.grid_tasks
            WHERE DATE(updated_at) = $1
            GROUP BY hardware_req
            """,
            today,
        )
        for row in rows:
            await conn.execute(
                """
                INSERT INTO grid.grid_analytics
                    (period_start, period_end, hardware_req, tasks_completed, tasks_failed, avg_duration_ms)
                VALUES ($1, $1, $2, $3, $4, $5)
                ON CONFLICT (period_start, hardware_req) DO UPDATE SET
                    tasks_completed = EXCLUDED.tasks_completed,
                    tasks_failed    = EXCLUDED.tasks_failed,
                    avg_duration_ms = EXCLUDED.avg_duration_ms,
                    updated_at      = NOW()
                """,
                today, row["hardware_req"], row["completed"], row["failed"], row["avg_ms"],
            )
            # Bridge to existing workspace_analytics table (schema_core.sql)
            module_key = f"grid:{row['hardware_req']}"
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


def start_dispatcher(pool: asyncpg.Pool) -> AsyncIOScheduler:
    scheduler = AsyncIOScheduler()
    scheduler.add_job(check_burst_conditions,       "interval", seconds=60,  args=[pool], id="burst_drain")
    scheduler.add_job(prune_stale_nodes_and_tasks,  "interval", seconds=60,  args=[pool], id="stale_node_pruning")
    scheduler.add_job(age_priorities,               "interval", minutes=15,  args=[pool], id="priority_aging")
    scheduler.add_job(rollup_grid_analytics,         "interval", minutes=60,  args=[pool], id="analytics_rollup")
    scheduler.start()
    return scheduler
```

### Preemption flow in `worker.py`

The worker maintains two concurrent asyncpg listener connections: `task_channel` (new work) and `override_channel` (preemption). When a `GLOBAL_BATCH_OVERRIDE` signal arrives:

1. `_preempt_flag` asyncio.Event is set
2. After the current LLM step completes, `execute_task()` checks the flag
3. Worker saves a JSON checkpoint to the task workspace (same format as `codingOS/overnight.py`: `{task_id, completed_steps, model, saved_at}`)
4. Calls `unload_model(model)` from `systemOS/llm.py`
5. Requeues task back to `PENDING`; processes burst batch; resumes when burst drains

---

## 6. Phase-by-Phase Implementation

### Phase 1 — Data Foundation

**Goal:** Grid schema live in Postgres, ORM and capabilities module importable.

**Files to create:**
- `systemOS/grid/__init__.py` — empty
- `systemOS/grid/schema.sql` — full DDL
- `systemOS/grid/models.py` — SQLAlchemy ORM (type-checking reference only; never used for writes)
- `systemOS/grid/capabilities.py` — see Section 2 above

**`systemOS/grid/schema.sql` — implement exactly:**
```sql
-- Run AFTER schema_core.sql has been applied.
-- psql -U daniel -d systemos -h localhost -p 5433 -f systemOS/grid/schema.sql

CREATE SCHEMA IF NOT EXISTS grid;

DO $$ BEGIN
    CREATE TYPE grid.task_status AS ENUM ('PENDING','LOCKED','RUNNING','FAILED','COMPLETED','BLOCKED');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
    CREATE TYPE grid.node_status AS ENUM ('IDLE','BUSY','OFFLINE','PREEMPTED');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS grid.projects (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name       VARCHAR(100) NOT NULL UNIQUE,
    category   VARCHAR(50)  NOT NULL,
    is_paused  BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS grid.nodes (
    id             VARCHAR(100) PRIMARY KEY,
    ollama_url     TEXT NOT NULL DEFAULT 'http://localhost:11434',
    capabilities   JSONB NOT NULL DEFAULT '[]',
    current_status grid.node_status DEFAULT 'IDLE',
    last_ping      TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS grid.grid_tasks (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    project_id   UUID NOT NULL REFERENCES grid.projects(id) ON DELETE CASCADE,
    status       grid.task_status DEFAULT 'PENDING',
    priority     INT CHECK (priority BETWEEN 1 AND 100) DEFAULT 50,
    dependencies UUID[] DEFAULT '{}',
    hardware_req VARCHAR(50) NOT NULL,
    target_model VARCHAR(100),
    payload      JSONB NOT NULL,
    payload_hash TEXT GENERATED ALWAYS AS (md5(payload::text)) STORED,
    results      JSONB,
    error_log    TEXT,
    node_id      VARCHAR(100) REFERENCES grid.nodes(id) ON DELETE SET NULL,
    created_at   TIMESTAMPTZ DEFAULT NOW(),
    updated_at   TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS grid.grid_analytics (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    period_start    DATE NOT NULL,
    period_end      DATE NOT NULL,
    hardware_req    VARCHAR(50) NOT NULL,
    tasks_completed INTEGER DEFAULT 0,
    tasks_failed    INTEGER DEFAULT 0,
    avg_duration_ms INTEGER,
    burst_overrides INTEGER DEFAULT 0,
    updated_at      TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (period_start, hardware_req)
);

-- Dedup: one active task per payload hash
CREATE UNIQUE INDEX IF NOT EXISTS idx_grid_tasks_dedup
    ON grid.grid_tasks (payload_hash)
    WHERE status IN ('PENDING', 'RUNNING', 'LOCKED');

-- Claim performance
CREATE INDEX IF NOT EXISTS idx_grid_tasks_claim
    ON grid.grid_tasks (status, priority DESC, created_at ASC);

-- DAG dependency walks
CREATE INDEX IF NOT EXISTS idx_grid_tasks_deps
    ON grid.grid_tasks USING GIN (dependencies);

-- NOTIFY trigger: fires pg_notify on every new PENDING task
CREATE OR REPLACE FUNCTION grid.notify_new_task()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.status = 'PENDING' THEN
        PERFORM pg_notify('task_channel', NEW.id::text);
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS grid_task_notify ON grid.grid_tasks;
CREATE TRIGGER grid_task_notify
    AFTER INSERT ON grid.grid_tasks
    FOR EACH ROW EXECUTE FUNCTION grid.notify_new_task();

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION grid.set_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN NEW.updated_at = NOW(); RETURN NEW; END;
$$;

DROP TRIGGER IF EXISTS grid_task_updated_at ON grid.grid_tasks;
CREATE TRIGGER grid_task_updated_at
    BEFORE UPDATE ON grid.grid_tasks
    FOR EACH ROW EXECUTE FUNCTION grid.set_updated_at();
```

**`systemOS/grid/models.py` — SQLAlchemy ORM (type-checking only; actual queries use raw asyncpg):**
```python
import enum, uuid
from datetime import datetime
from sqlalchemy import Column, String, Integer, Boolean, Text, Enum as SAEnum, TIMESTAMP, ForeignKey, ARRAY
from sqlalchemy.dialects.postgresql import UUID, JSONB
from sqlalchemy.orm import declarative_base

Base = declarative_base()

class TaskStatus(str, enum.Enum):
    PENDING   = "PENDING"
    LOCKED    = "LOCKED"
    RUNNING   = "RUNNING"
    FAILED    = "FAILED"
    COMPLETED = "COMPLETED"
    BLOCKED   = "BLOCKED"

class NodeStatus(str, enum.Enum):
    IDLE      = "IDLE"
    BUSY      = "BUSY"
    OFFLINE   = "OFFLINE"
    PREEMPTED = "PREEMPTED"

class GridProject(Base):
    __tablename__ = "projects"
    __table_args__ = {"schema": "grid"}
    id         = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    name       = Column(String(100), nullable=False, unique=True)
    category   = Column(String(50), nullable=False)
    is_paused  = Column(Boolean, default=False)
    created_at = Column(TIMESTAMP(timezone=True), default=datetime.utcnow)

class GridNode(Base):
    __tablename__ = "nodes"
    __table_args__ = {"schema": "grid"}
    id             = Column(String(100), primary_key=True)
    ollama_url     = Column(Text, nullable=False, default="http://localhost:11434")
    capabilities   = Column(JSONB, nullable=False, default=list)
    current_status = Column(SAEnum(NodeStatus, schema="grid"), default=NodeStatus.IDLE)
    last_ping      = Column(TIMESTAMP(timezone=True), default=datetime.utcnow)

class GridTask(Base):
    __tablename__ = "grid_tasks"
    __table_args__ = {"schema": "grid"}
    id           = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    project_id   = Column(UUID(as_uuid=True), ForeignKey("grid.projects.id", ondelete="CASCADE"), nullable=False)
    status       = Column(SAEnum(TaskStatus, schema="grid"), default=TaskStatus.PENDING)
    priority     = Column(Integer, default=50)
    dependencies = Column(ARRAY(UUID(as_uuid=True)), default=list)
    hardware_req = Column(String(50), nullable=False)
    target_model = Column(String(100))
    payload      = Column(JSONB, nullable=False)
    # payload_hash is GENERATED ALWAYS — do NOT add as a writeable column
    results      = Column(JSONB)
    error_log    = Column(Text)
    node_id      = Column(String(100), ForeignKey("grid.nodes.id", ondelete="SET NULL"))
    created_at   = Column(TIMESTAMP(timezone=True), default=datetime.utcnow)
    updated_at   = Column(TIMESTAMP(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
```

**Reuse from existing systemOS:**
```python
from systemOS.config.models import MODELS  # in capabilities.py
```

**Verify Phase 1:**
```bash
psql -U daniel -d systemos -h localhost -p 5433 -f systemOS/grid/schema.sql
psql -U daniel -d systemos -h localhost -p 5433 -c "\dt grid.*"
# Should show: grid.grid_analytics, grid.grid_tasks, grid.nodes, grid.projects

python3 -c "from systemOS.grid.models import GridTask; print('ORM ok')"
python3 -c "from systemOS.grid.capabilities import build_capabilities; print(build_capabilities(64.0))"
# Should print: ['cpu_only', 'gpu_diffusion', 'llm_26b', 'llm_31b', 'llm_8b', 'llm_code_32b']
```

---

### Phase 2 — FastAPI Hub (port 8600)

**Goal:** Hub API with enqueue, status, node ping, queue depth endpoints. Dispatcher starts on app startup.

**Files to create:**
- `systemOS/grid/db.py` — asyncpg pool factory and FastAPI dependency
- `systemOS/grid/hub.py` — FastAPI app + all endpoints
- `systemOS/grid/dispatcher.py` — APScheduler setup (full file in Section 5 above)
- `systemOS/deploy/grid-hub.service` — systemd unit

**`systemOS/grid/db.py`:**
```python
import asyncpg, os
from typing import AsyncGenerator

_pool: asyncpg.Pool | None = None

async def create_pool() -> asyncpg.Pool:
    global _pool
    _pool = await asyncpg.create_pool(
        dsn=os.environ["DATABASE_URL"],
        min_size=2,
        max_size=10,
    )
    return _pool

async def get_pool() -> asyncpg.Pool:
    if _pool is None:
        raise RuntimeError("DB pool not initialised — call create_pool() at startup")
    return _pool

async def get_db_conn() -> AsyncGenerator:
    pool = await get_pool()
    async with pool.acquire() as conn:
        yield conn
```

**`systemOS/grid/hub.py` — implement these endpoints:**
```python
from contextlib import asynccontextmanager
from fastapi import FastAPI, HTTPException, Depends
from systemOS.grid import db
from systemOS.grid.dispatcher import start_dispatcher

@asynccontextmanager
async def lifespan(app: FastAPI):
    pool = await db.create_pool()
    start_dispatcher(pool)
    yield

app = FastAPI(title="GTQ Hub", version="1.0", lifespan=lifespan)

@app.post("/api/tasks/enqueue", status_code=201)
async def enqueue_task(req: EnqueueRequest, conn=Depends(db.get_db_conn)):
    # Full implementation in Section 3 above

@app.get("/api/tasks/{task_id}")
async def get_task(task_id: UUID, conn=Depends(db.get_db_conn)):
    row = await conn.fetchrow("SELECT * FROM grid.grid_tasks WHERE id = $1", task_id)
    if not row:
        raise HTTPException(404, "Task not found")
    return dict(row)

@app.get("/api/tasks/{task_id}/deps")
async def task_dep_status(task_id: UUID, conn=Depends(db.get_db_conn)):
    """Recursive DAG status walk (depth guard: 10 levels)."""
    rows = await conn.fetch("""
        WITH RECURSIVE dep_tree AS (
            SELECT id, status, dependencies, 0 AS depth
            FROM grid.grid_tasks WHERE id = $1
            UNION ALL
            SELECT t.id, t.status, t.dependencies, dt.depth + 1
            FROM grid.grid_tasks t
            JOIN dep_tree dt ON t.id = ANY(dt.dependencies)
            WHERE dt.depth < 10
        )
        SELECT id, status, depth FROM dep_tree ORDER BY depth
    """, task_id)
    return {"task_id": str(task_id), "dependency_tree": [dict(r) for r in rows]}

@app.post("/api/nodes/ping", status_code=200)
async def node_ping(req: NodePingRequest, conn=Depends(db.get_db_conn)):
    await conn.execute("""
        INSERT INTO grid.nodes (id, ollama_url, capabilities, last_ping)
        VALUES ($1, $2, $3::jsonb, NOW())
        ON CONFLICT (id) DO UPDATE SET
            ollama_url     = EXCLUDED.ollama_url,
            capabilities   = EXCLUDED.capabilities,
            last_ping      = NOW(),
            current_status = 'IDLE'::grid.node_status
    """, req.node_id, req.ollama_url, json.dumps(req.capabilities))
    return {"ok": True}

@app.get("/api/nodes/")
async def list_nodes(conn=Depends(db.get_db_conn)):
    rows = await conn.fetch("SELECT * FROM grid.nodes ORDER BY last_ping DESC")
    return [dict(r) for r in rows]

@app.get("/api/queue/depth")
async def queue_depth(conn=Depends(db.get_db_conn)):
    rows = await conn.fetch(
        "SELECT hardware_req, status, COUNT(*) AS count "
        "FROM grid.grid_tasks GROUP BY hardware_req, status ORDER BY hardware_req, status"
    )
    return [dict(r) for r in rows]
```

**`systemOS/deploy/grid-hub.service`** — copy `prisma-web.service` structure exactly, change only these lines:
```ini
Description=GTQ Hub (Grid Task Queue API)
WorkingDirectory=/home/szmyt/server-services/systemOS
EnvironmentFile=/home/szmyt/server-services/systemOS/grid/.env
ExecStart=/home/szmyt/server-services/systemOS/venv/bin/uvicorn systemOS.grid.hub:app --host 0.0.0.0 --port 8600
```

**Verify Phase 2:**
```bash
cd /home/szmyt/server-services
uvicorn systemOS.grid.hub:app --port 8600 &

# Create a project first
psql -U daniel -d systemos -h localhost -p 5433 -c \
  "INSERT INTO grid.projects (name, category) VALUES ('test-project', 'test') RETURNING id;"

# Enqueue a task (replace <uuid> with the project id above)
curl -s -X POST http://localhost:8600/api/tasks/enqueue \
  -H 'Content-Type: application/json' \
  -d '{"project_id":"<uuid>","hardware_req":"llm_8b","payload":{"prompt":"hello"}}' | python3 -m json.tool
# Expect: {"task_id":"...","deduplicated":false,"status":"PENDING"}

# Enqueue same payload again — should be deduplicated
# Expect: {"task_id":"<same-uuid>","deduplicated":true,"status":"PENDING"}
```

---

### Phase 3 — Worker Node Daemon

**Goal:** Daemon runs on any machine, self-registers, claims and executes tasks atomically.

**Files to create:**
- `systemOS/grid/worker.py` — full async worker
- `systemOS/deploy/grid-worker.service` — systemd unit
- `systemOS/grid/.env.example` — per-node config template

**`systemOS/grid/worker.py` — implement these functions:**
```python
import asyncio, json, logging, os
from datetime import datetime
from pathlib import Path
import asyncpg, httpx
from dotenv import load_dotenv
from systemOS.llm import complete, unload_model
from systemOS.grid.capabilities import build_capabilities, model_for_task
from systemOS.mcp.notify import notify_error  # push on every FAILED

logger = logging.getLogger(__name__)

_preempt_flag: asyncio.Event = asyncio.Event()
_preempt_hw:   str = ""
_current_caps: list[str] = []
node_id:       str = ""
node_ollama:   str = ""


async def claim_task(conn: asyncpg.Connection, caps: list[str]) -> asyncpg.Record | None:
    """Atomic claim: PENDING → LOCKED. Returns full task row or None."""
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
    """LOCKED → RUNNING → COMPLETED | FAILED. Checks preempt flag between steps."""
    async with pool.acquire() as conn:
        await conn.execute(
            "UPDATE grid.grid_tasks SET status = 'RUNNING'::grid.task_status WHERE id = $1",
            task["id"],
        )
    try:
        target_model = task["target_model"] or model_for_task(task["hardware_req"])
        payload      = task["payload"] if isinstance(task["payload"], dict) else json.loads(task["payload"])
        steps        = payload.get("steps", [payload])

        result = ""
        for step_idx, step in enumerate(steps):
            if _preempt_flag.is_set():
                _save_checkpoint(task, step_idx, target_model)
                await unload_model(target_model, wait_secs=20)
                _preempt_flag.clear()
                async with pool.acquire() as conn:
                    await conn.execute(
                        "UPDATE grid.grid_tasks "
                        "SET status='PENDING'::grid.task_status, node_id=NULL WHERE id=$1",
                        task["id"],
                    )
                logger.info("[GTQ] Task %s preempted at step %d and requeued", task["id"], step_idx)
                return

            messages = step.get("messages", [{"role": "user", "content": step.get("prompt", "")}])
            result   = await complete(messages=messages, model=target_model)

        async with pool.acquire() as conn:
            await conn.execute(
                "UPDATE grid.grid_tasks "
                "SET status='COMPLETED'::grid.task_status, results=$2::jsonb WHERE id=$1",
                task["id"], json.dumps({"output": result}),
            )

    except Exception as exc:
        logger.error("[GTQ] Task %s failed: %s", task["id"], exc)
        async with pool.acquire() as conn:
            await conn.execute(
                "UPDATE grid.grid_tasks "
                "SET status='FAILED'::grid.task_status, error_log=$2 WHERE id=$1",
                task["id"], str(exc),
            )
        await notify_error(f"GTQ task {task['id']} failed: {exc}")


def _save_checkpoint(task: asyncpg.Record, completed_steps: int, model: str) -> None:
    """JSON checkpoint — same structure as codingOS/overnight.py for consistency."""
    payload   = task["payload"] if isinstance(task["payload"], dict) else json.loads(task["payload"])
    workspace = payload.get("workspace", "/tmp")
    Path(workspace, ".overnight_checkpoint.json").write_text(json.dumps({
        "task_id":         str(task["id"]),
        "completed_steps": completed_steps,
        "model":           model,
        "saved_at":        datetime.utcnow().isoformat(),
    }))


def _override_handler(conn, pid, channel, payload: str) -> None:
    global _preempt_hw
    if payload.startswith("GLOBAL_BATCH_OVERRIDE:"):
        hw = payload.split(":", 1)[1]
        if hw in _current_caps:
            _preempt_hw = hw
            _preempt_flag.set()
            logger.info("[GTQ] Preempt signal received for hw=%s", hw)


async def listen_for_overrides(pool: asyncpg.Pool) -> None:
    async with pool.acquire() as conn:
        await conn.add_listener("override_channel", _override_handler)
        while True:
            await asyncio.sleep(1)


async def register_node(hub_url: str) -> None:
    caps = build_capabilities()
    async with httpx.AsyncClient(timeout=10.0) as client:
        await client.post(f"{hub_url}/api/nodes/ping", json={
            "node_id":      node_id,
            "ollama_url":   node_ollama,
            "capabilities": caps,
        })
    logger.info("[GTQ] Registered node %s caps=%s", node_id, caps)


async def _reset_stale_tasks(pool: asyncpg.Pool) -> None:
    """On startup: reset LOCKED/RUNNING tasks older than 10 min back to PENDING."""
    async with pool.acquire() as conn:
        result = await conn.execute(
            "UPDATE grid.grid_tasks "
            "SET status='PENDING'::grid.task_status, node_id=NULL "
            "WHERE status IN ('LOCKED'::grid.task_status, 'RUNNING'::grid.task_status) "
            "AND age(NOW(), updated_at) > INTERVAL '10 minutes'"
        )
        if result != "UPDATE 0":
            logger.warning("[GTQ] Startup cleanup: %s stale tasks reset", result.split()[-1])


async def worker_loop(pool: asyncpg.Pool, caps: list[str]) -> None:
    wake_event = asyncio.Event()
    asyncio.create_task(listen_for_overrides(pool))

    async with pool.acquire() as listen_conn:
        await listen_conn.add_listener("task_channel", lambda *_: wake_event.set())
        wake_event.set()  # check on startup for pre-existing PENDING tasks
        while True:
            await wake_event.wait()
            wake_event.clear()
            async with pool.acquire() as work_conn:
                task = await claim_task(work_conn, caps)
            if task:
                asyncio.create_task(execute_task(task, pool))


async def main() -> None:
    global node_id, node_ollama, _current_caps
    load_dotenv(Path(__file__).parent / ".env")

    node_id      = os.environ["NODE_ID"]
    node_ollama  = os.environ.get("NODE_OLLAMA_URL", "http://localhost:11434")
    hub_url      = os.environ["HUB_URL"]
    database_url = os.environ["DATABASE_URL"]

    pool = await asyncpg.create_pool(dsn=database_url, min_size=1, max_size=3)
    await _reset_stale_tasks(pool)

    _current_caps = build_capabilities()
    await register_node(hub_url)

    logger.info("[GTQ] Worker %s starting — caps=%s", node_id, _current_caps)
    await worker_loop(pool, _current_caps)


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    asyncio.run(main())
```

**`systemOS/deploy/grid-worker.service`:**
```ini
[Unit]
Description=GTQ Worker Node Daemon
After=network.target

[Service]
User=szmyt
Group=szmyt
WorkingDirectory=/home/szmyt/server-services/systemOS
Environment=PYTHONPATH=/home/szmyt/server-services
EnvironmentFile=/home/szmyt/server-services/systemOS/grid/.env
ExecStart=/home/szmyt/server-services/systemOS/venv/bin/python3 -m systemOS.grid.worker
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

**`systemOS/grid/.env.example`:**
```
# CRITICAL: For remote worker machines, replace 'localhost' with the Hub machine's LAN or Tailscale IP (e.g., 100.76.139.41)
DATABASE_URL=postgresql://daniel@localhost:5433/systemos
HUB_URL=http://localhost:8600
NODE_ID=mac_studio_64gb
NODE_VRAM_GB=64.0
NODE_OLLAMA_URL=http://localhost:11434
GTQ_BURST_THRESHOLD=25
```

**Verify Phase 3:**
```bash
# Terminal 1: hub
uvicorn systemOS.grid.hub:app --port 8600

# Terminal 2: worker
NODE_ID=test NODE_VRAM_GB=64.0 NODE_OLLAMA_URL=http://localhost:11434 \
  HUB_URL=http://localhost:8600 DATABASE_URL=postgresql://daniel@localhost:5433/systemos \
  python3 -m systemOS.grid.worker

# Terminal 3: enqueue and watch DB
curl -X POST http://localhost:8600/api/tasks/enqueue \
  -H 'Content-Type: application/json' \
  -d '{"project_id":"<uuid>","hardware_req":"llm_8b","payload":{"prompt":"Say hello"}}'

psql -U daniel -d systemos -h localhost -p 5433 \
  -c "SELECT id, status, node_id FROM grid.grid_tasks ORDER BY created_at DESC LIMIT 5;"
```

---

### Phase 4 — DAG, Priority Aging, Analytics Bridge

**Goal:** Full dependency resolution, priority aging running, grid stats bridged to `workspace_analytics`.

**Files to edit:**
- `systemOS/grid/dispatcher.py` — full implementation already in Section 5 above; `start_dispatcher()` is called from hub lifespan in Phase 2

**Verify Phase 4:**
```sql
-- 1. DAG dependency check
INSERT INTO grid.grid_tasks (project_id, hardware_req, payload, priority)
VALUES ('<project-uuid>', 'llm_8b', '{"prompt":"parent"}', 50) RETURNING id;

INSERT INTO grid.grid_tasks (project_id, hardware_req, payload, priority, dependencies)
VALUES ('<project-uuid>', 'llm_8b', '{"prompt":"child"}', 50, ARRAY['<parent-id>']::uuid[]);
-- Worker skips child until parent is COMPLETED, then claims it automatically.

-- 2. Priority aging check
INSERT INTO grid.grid_tasks (project_id, hardware_req, payload, priority, created_at)
VALUES ('<project-uuid>', 'cpu_only', '{"prompt":"old"}', 50, NOW() - INTERVAL '13 hours');
-- Trigger age_priorities() or wait 15m. Confirm priority = 51.

-- 3. Analytics bridge check (after completing a task)
SELECT * FROM grid.grid_analytics WHERE period_start = CURRENT_DATE;
SELECT * FROM workspace_analytics WHERE workspace = 'grid';
```

---

## Critical File Reference

| File | Purpose |
|------|---------|
| `systemOS/llm.py` | `complete()`, `complete_ex()`, `unload_model()` — all LLM calls and VRAM eviction |
| `systemOS/config/models.py` | `MODELS` dict, `get_model()` — source of truth for model→hardware_req |
| `systemOS/db/schema_core.sql` | Existing tables — do NOT duplicate `tasks`, `task_steps`, `workspace_analytics` |
| `systemOS/deploy/prisma-web.service` | Systemd template — copy structure exactly for grid-hub and grid-worker |
| `codingOS/overnight.py` | `.overnight_checkpoint.json` format to reuse in preemption save |
| `systemOS/mcp/notify.py` | `notify_error()` — call on every FAILED task transition |
| `systemOS/requirements.txt` | `asyncpg==0.29.0` required — already added |
| `systemOS/GRID_QUEUE_SPEC.md` | Original spec — this guide is a companion, not a replacement |

---

## Coder LLM Rules

1. Use `asyncpg` exclusively for all async DB calls in hub and worker. Do not use psycopg2 in new code.
2. `payload_hash` is `GENERATED ALWAYS` — never include in `INSERT` or ORM write path.
3. All asyncpg enum casts must be schema-qualified: `'PENDING'::grid.task_status`.
4. Do NOT import anything from `systemOS.grid` in `systemOS/__init__.py` — keep that file empty.
5. `DATABASE_URL=postgresql://daniel@localhost:5433/systemos` on all machines. Port is **5433**, not 5432.
6. Every `execute_task()` exception path must set `status = 'FAILED'` and write `error_log`. A task must never remain in `LOCKED` or `RUNNING` after a crash.
7. `notify_error()` from `systemOS/mcp/notify.py` must be called on every `FAILED` transition.
8. Do NOT create a `requirements.txt` inside `systemOS/grid/` — all dependencies live in `systemOS/requirements.txt`.
