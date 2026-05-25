# systemOS/grid/hub.py
import asyncio
import json
import logging
import hashlib
from uuid import UUID
from typing import AsyncGenerator
from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException, Depends
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import StreamingResponse
from pydantic import BaseModel

from systemOS.grid import db
from systemOS.grid.dispatcher import start_dispatcher

logger = logging.getLogger(__name__)

# ── Pydantic Request Models ───────────────────────────────────────────────────

class EnqueueRequest(BaseModel):
    project_id:   UUID
    hardware_req: str
    priority:     int = 50
    payload:      dict
    dependencies: list[UUID] = []
    target_model: str | None = None

class NodePingRequest(BaseModel):
    node_id:      str
    ollama_url:   str
    capabilities: list[str]

# ── Native Server-Sent Events (SSE) Broker ───────────────────────────────────

class SSEBroker:
    def __init__(self):
        self.listeners: list[asyncio.Queue] = []

    def register(self) -> asyncio.Queue:
        q = asyncio.Queue()
        self.listeners.append(q)
        return q

    def remove(self, q: asyncio.Queue):
        if q in self.listeners:
            self.listeners.remove(q)

    def broadcast(self, event_type: str, data: dict):
        for q in list(self.listeners):
            q.put_nowait({"event": event_type, "data": data})

sse_broker = SSEBroker()

async def pg_event_listener(pool) -> None:
    """Listens to PostgreSQL notification events and broadcasts them to all SSE clients."""
    try:
        async with pool.acquire() as conn:
            # Register channels
            await conn.add_listener("task_channel", lambda *args: sse_broker.broadcast("task_updated", {"id": args[2]}))
            await conn.add_listener("override_channel", lambda *args: sse_broker.broadcast("override_triggered", {"payload": args[2]}))
            logger.info("[GTQ] Registered database event listeners on task_channel and override_channel.")
            while True:
                await asyncio.sleep(1)
    except Exception as e:
        logger.error("[GTQ] Database listener crashed: %s", e)

# ── FastAPI Lifespan & App Setup ──────────────────────────────────────────────

@asynccontextmanager
async def lifespan(app: FastAPI):
    # Initialize connection pool
    pool = await db.create_pool()
    # Boot the background triggers scheduler
    start_dispatcher(pool)
    # Start pg_notify listener task
    listener_task = asyncio.create_task(pg_event_listener(pool))
    
    yield
    
    # Graceful shutdown
    listener_task.cancel()
    if db._pool:
        await db._pool.close()

app = FastAPI(title="systemOS Grid Task Queue Hub", version="1.0", lifespan=lifespan)

# Allow CORS for development Vite frontend on port 5173
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Restrict to dev port 5173 or * for local-trusted access
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── REST Endpoints ────────────────────────────────────────────────────────────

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
    return {"task_id": str(row["id"]), "deduplicated": False, "status": "PENDING"}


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


@app.get("/api/stream/events")
async def stream_events():
    """Server-Sent Events stream delivering real-time database updates to the client."""
    q = sse_broker.register()
    async def event_generator() -> AsyncGenerator[str, None]:
        try:
            # Yield initial handshake connection event
            yield "event: connected\ndata: {}\n\n"
            while True:
                event = await q.get()
                yield f"event: {event['event']}\ndata: {json.dumps(event['data'])}\n\n"
        except asyncio.CancelledError:
            sse_broker.remove(q)
            raise

    return StreamingResponse(event_generator(), media_type="text/event-stream")
