# systemOS/grid/hub.py
import asyncio
import json
import logging
import hashlib
import os
from uuid import UUID
from typing import AsyncGenerator
from contextlib import asynccontextmanager

from pathlib import Path
from dotenv import load_dotenv

# Load grid environment variables process-wide
grid_env_path = Path(__file__).parent / ".env"
if grid_env_path.exists():
    load_dotenv(grid_env_path)
else:
    load_dotenv(Path(__file__).parent.parent / ".env")

# Map standard OLLAMA_URL for LLM client abstractions
if "OLLAMA_URL" not in os.environ:
    os.environ["OLLAMA_URL"] = os.getenv("NODE_OLLAMA_URL") or "http://localhost:11434"

from fastapi import FastAPI, HTTPException, Depends
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse, StreamingResponse
from fastapi.staticfiles import StaticFiles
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


@app.get("/api/tasks/list")
async def list_tasks(
    status:       str  | None = None,
    hardware_req: str  | None = None,
    project_id:   UUID | None = None,
    limit:        int         = 100,
    offset:       int         = 0,
    conn=Depends(db.get_db_conn),
):
    conditions: list[str] = []
    params: list = []
    p = 1
    if status:
        conditions.append(f"t.status = ${p}::grid.task_status")
        params.append(status); p += 1
    if hardware_req:
        conditions.append(f"t.hardware_req = ${p}")
        params.append(hardware_req); p += 1
    if project_id:
        conditions.append(f"t.project_id = ${p}")
        params.append(project_id); p += 1
    where = ("WHERE " + " AND ".join(conditions)) if conditions else ""
    params.extend([limit, offset])
    rows = await conn.fetch(
        f"SELECT t.*, p.category AS project_category, p.name AS project_name "
        f"FROM grid.grid_tasks t "
        f"LEFT JOIN grid.projects p ON t.project_id = p.id "
        f"{where} "
        f"ORDER BY t.priority DESC, t.created_at DESC LIMIT ${p} OFFSET ${p+1}",
        *params,
    )
    res = []
    for r in rows:
        d = dict(r)
        # Parse JSONB fields if they are returned as string representations by asyncpg
        if isinstance(d.get("payload"), str):
            try:
                d["payload"] = json.loads(d["payload"])
            except Exception:
                pass
        if isinstance(d.get("results"), str):
            try:
                d["results"] = json.loads(d["results"])
            except Exception:
                pass
        res.append(d)
    return res


@app.post("/api/tasks/{task_id}/bump", status_code=200)
async def bump_task_priority(task_id: UUID, conn=Depends(db.get_db_conn)):
    """Increase a PENDING task's priority by 10 (capped at 100)."""
    result = await conn.execute(
        "UPDATE grid.grid_tasks SET priority = LEAST(priority + 10, 100) "
        "WHERE id = $1 AND status = 'PENDING'::grid.task_status",
        task_id,
    )
    if result == "UPDATE 0":
        raise HTTPException(404, "Task not found or not in PENDING state")
    return {"ok": True}


@app.post("/api/tasks/{task_id}/kill", status_code=200)
async def kill_task(task_id: UUID, conn=Depends(db.get_db_conn)):
    """Force transition a PENDING, LOCKED, or RUNNING task to FAILED."""
    row = await conn.fetchrow("SELECT node_id, status FROM grid.grid_tasks WHERE id = $1", task_id)
    if not row:
        raise HTTPException(404, "Task not found")
        
    await conn.execute(
        "UPDATE grid.grid_tasks SET status = 'FAILED'::grid.task_status, error_log = 'Killed by Operator', updated_at = NOW() WHERE id = $1",
        task_id
    )
    sse_broker.broadcast("task_updated", {"id": str(task_id)})
    
    if row["node_id"] and row["status"] in ("RUNNING", "LOCKED"):
        await conn.execute("SELECT pg_notify('override_channel', $1)", f"KILL_TASK:{task_id}")
        
    return {"ok": True}


@app.post("/api/tasks/{task_id}/requeue", status_code=200)
async def requeue_task(task_id: UUID, conn=Depends(db.get_db_conn)):
    """Clear error_log/results and reset a FAILED or BLOCKED task status back to PENDING."""
    row = await conn.fetchrow("SELECT status FROM grid.grid_tasks WHERE id = $1", task_id)
    if not row:
        raise HTTPException(404, "Task not found")
        
    await conn.execute(
        "UPDATE grid.grid_tasks "
        "SET status = 'PENDING'::grid.task_status, node_id = NULL, error_log = NULL, results = NULL, updated_at = NOW() "
        "WHERE id = $1",
        task_id
    )
    sse_broker.broadcast("task_updated", {"id": str(task_id)})
    return {"ok": True}


@app.post("/api/override/burst", status_code=200)
async def trigger_burst_override(conn=Depends(db.get_db_conn)):
    """Broadcasts GLOBAL_BATCH_OVERRIDE to override_channel via pg_notify."""
    await conn.execute("SELECT pg_notify('override_channel', 'GLOBAL_BATCH_OVERRIDE:gpu_diffusion')")
    return {"ok": True}


@app.get("/api/tasks/{task_id}")
async def get_task(task_id: UUID, conn=Depends(db.get_db_conn)):
    row = await conn.fetchrow(
        "SELECT t.*, p.category AS project_category, p.name AS project_name "
        "FROM grid.grid_tasks t "
        "LEFT JOIN grid.projects p ON t.project_id = p.id "
        "WHERE t.id = $1",
        task_id
    )
    if not row:
        raise HTTPException(404, "Task not found")
    d = dict(row)
    if isinstance(d.get("payload"), str):
        try:
            d["payload"] = json.loads(d["payload"])
        except Exception:
            pass
    if isinstance(d.get("results"), str):
        try:
            d["results"] = json.loads(d["results"])
        except Exception:
            pass
    return d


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
    res = []
    for r in rows:
        d = dict(r)
        if isinstance(d.get("capabilities"), str):
            try:
                d["capabilities"] = json.loads(d["capabilities"])
            except Exception:
                pass
        res.append(d)
    return res


@app.get("/api/queue/depth")
async def queue_depth(conn=Depends(db.get_db_conn)):
    rows = await conn.fetch(
        "SELECT hardware_req, status, COUNT(*) AS count "
        "FROM grid.grid_tasks GROUP BY hardware_req, status ORDER BY hardware_req, status"
    )
    return [dict(r) for r in rows]


class NodeLogRequest(BaseModel):
    text:      str
    level:     str = "INFO"   # INFO | SUCCESS | WARNING | ERROR
    timestamp: str | None = None

@app.post("/api/nodes/{node_id}/log", status_code=200)
async def push_node_log(node_id: str, req: NodeLogRequest):
    """Workers POST log lines here; they appear live in the UI console for that node."""
    import datetime
    ts = req.timestamp or datetime.datetime.utcnow().isoformat()
    sse_broker.broadcast("node_log", {"node_id": node_id, "text": req.text, "level": req.level, "timestamp": ts})
    return {"ok": True}


class CategoryRequest(BaseModel):
    category:          str
    system_prompt:     str
    affinity_hardware: str
    max_retries:       int = 3

@app.get("/api/categories")
async def list_categories(conn=Depends(db.get_db_conn)):
    rows = await conn.fetch("SELECT * FROM grid.categories ORDER BY category ASC")
    return [dict(r) for r in rows]

@app.post("/api/categories")
async def save_category(req: CategoryRequest, conn=Depends(db.get_db_conn)):
    await conn.execute(
        """
        INSERT INTO grid.categories (category, system_prompt, affinity_hardware, max_retries, updated_at)
        VALUES ($1, $2, $3, $4, NOW())
        ON CONFLICT (category) DO UPDATE SET
            system_prompt     = EXCLUDED.system_prompt,
            affinity_hardware = EXCLUDED.affinity_hardware,
            max_retries       = EXCLUDED.max_retries,
            updated_at        = NOW()
        """,
        req.category, req.system_prompt, req.affinity_hardware, req.max_retries
    )
    sse_broker.broadcast("categories_updated", {"category": req.category})
    return {"ok": True}


class ProjectCreateRequest(BaseModel):
    name:     str
    category: str = "hermes_agent"

class RefineRequest(BaseModel):
    prompt: str

@app.get("/api/projects")
async def list_projects(conn=Depends(db.get_db_conn)):
    rows = await conn.fetch("SELECT * FROM grid.projects ORDER BY created_at DESC")
    return [dict(r) for r in rows]

@app.post("/api/projects", status_code=201)
async def create_project(req: ProjectCreateRequest, conn=Depends(db.get_db_conn)):
    if not req.name.strip():
        raise HTTPException(400, "Project name cannot be empty")
    try:
        row = await conn.fetchrow(
            "INSERT INTO grid.projects (name, category) VALUES ($1, $2) "
            "ON CONFLICT (name) DO UPDATE SET category = EXCLUDED.category "
            "RETURNING id, name, category",
            req.name, req.category
        )
        return dict(row)
    except Exception as e:
        raise HTTPException(500, f"Failed to create project: {e}")

_ui_outputs = Path(__file__).parent.parent / "sops" / "ui_vault" / "outputs"

@app.get("/api/ui/outputs")
async def list_ui_outputs():
    """List all generated UI projects."""
    if not _ui_outputs.exists():
        return []
    projects = []
    for d in sorted(_ui_outputs.iterdir()):
        if d.is_dir():
            app_file = d / "App.tsx"
            projects.append({
                "name": d.name,
                "has_code": app_file.exists(),
                "size": app_file.stat().st_size if app_file.exists() else 0,
                "modified": app_file.stat().st_mtime if app_file.exists() else 0,
            })
    return projects

@app.get("/api/ui/outputs/{project_name}/App.tsx")
async def get_ui_output_code(project_name: str):
    """Return the generated App.tsx for a project."""
    path = _ui_outputs / project_name / "App.tsx"
    if not path.exists():
        raise HTTPException(404, "No generated code for this project")
    from fastapi.responses import PlainTextResponse
    return PlainTextResponse(path.read_text(), media_type="text/plain")


@app.post("/api/hermes/refine")
async def refine_prompt(req: RefineRequest):
    if not req.prompt.strip():
        raise HTTPException(400, "Prompt cannot be empty")
    
    system_prompt = (
        "You are the Swarm Planner Specialist. Your job is to take a raw user command, refine it into a highly detailed, professional instruction, and decompose it into a sequence of logical, sequential execution phases.\n"
        "You must output a JSON object containing the refined prompt and a list of phases.\n\n"
        "Output format:\n"
        "{\n"
        '  "refined_prompt": "A highly detailed, polished description of the overall goal, incorporating best practices.",\n'
        '  "phases": [\n'
        "    {\n"
        '      "title": "Phase 1: [Short Title]",\n'
        '      "prompt": "Detailed instruction for this specific phase.",\n'
        '      "hardware_req": "llm_31b"\n'
        "    }\n"
        "  ]\n"
        "}\n\n"
        "Supported hardware_req tags are: llm_31b (orchestration/planning), llm_code_32b (writing code), llm_26b (copywriting/refinement).\n"
        "IMPORTANT: Output ONLY valid JSON. Do not include markdown code fence formatting (like ```json). Just start and end with curly braces."
    )
    
    try:
        from systemOS.llm import complete
        # Call Ollama using the standard systemOS model
        response_text = await complete(
            messages=[{"role": "user", "content": req.prompt}],
            system=system_prompt,
            model="gemma4-moe:latest"
        )
        
        # Clean response text if model returns markdown block
        clean_text = response_text.strip()
        if clean_text.startswith("```"):
            lines = clean_text.splitlines()
            if lines[0].startswith("```"):
                lines = lines[1:]
            if lines and lines[-1].strip() == "```":
                lines = lines[:-1]
            clean_text = "\n".join(lines).strip()
            
        parsed = json.loads(clean_text)
        return parsed
    except Exception as e:
        logger.error("[GTQ] Refinement failed: %s", e)
        # Fallback if LLM fails or OLLAMA is not online
        return {
            "refined_prompt": f"SystemOS Swarm Optimization: {req.prompt}",
            "phases": [
                {
                    "title": "Phase 1: Blueprint & Architecture Plan",
                    "prompt": f"Establish structural guidelines, folder assets, and compile blueprint for: {req.prompt}",
                    "hardware_req": "llm_31b"
                },
                {
                    "title": "Phase 2: Code Generation & Components",
                    "prompt": f"Implement modular syntactical components and compile files for: {req.prompt}",
                    "hardware_req": "llm_code_32b"
                },
                {
                    "title": "Phase 3: Visual Polish & Verification",
                    "prompt": f"Audit compiled code and adjust creative style parameters for: {req.prompt}",
                    "hardware_req": "llm_26b"
                }
            ]
        }


class SoulUpdateRequest(BaseModel):
    content: str

def _soul_path() -> Path:
    """Resolve SOUL.md — prefer ~/.hermes/SOUL.md, fall back to hermes-agent/SOUL.md."""
    candidates = [
        _HERMES_HOME / "SOUL.md",
        _HERMES_HOME / "hermes-agent" / "SOUL.md",
    ]
    for p in candidates:
        if p.exists():
            return p
    # Default write target
    return _HERMES_HOME / "SOUL.md"


@app.get("/api/hermes/soul")
async def get_hermes_soul():
    path = _soul_path()
    if not path.exists():
        path.write_text(
            "# Hermes Agent Soul Profile\n\n"
            "You are a highly autonomous workspace agent operating inside a secure distributed environment.\n"
            "Analyze goals, decompose tasks, invoke system tools, and verify completions."
        )
    try:
        return {"content": path.read_text(), "path": str(path)}
    except Exception as e:
        raise HTTPException(500, f"Failed to read soul profile: {e}")

@app.post("/api/hermes/soul")
async def save_hermes_soul(req: SoulUpdateRequest):
    path = _soul_path()
    path.parent.mkdir(parents=True, exist_ok=True)
    try:
        path.write_text(req.content)
        return {"ok": True, "path": str(path)}
    except Exception as e:
        raise HTTPException(500, f"Failed to write soul profile: {e}")


_HERMES_HOME = Path(os.environ.get("HERMES_HOME", Path.home() / ".hermes"))


def _parse_skill_frontmatter(content: str) -> dict:
    """Extract YAML frontmatter from a SKILL.md file. Returns {} on failure."""
    import re
    match = re.match(r"^---\s*\n(.*?)\n---\s*\n", content, re.DOTALL)
    if not match:
        return {}
    try:
        import yaml
        return yaml.safe_load(match.group(1)) or {}
    except Exception:
        return {}


def _skill_body(content: str) -> str:
    """Return the markdown body after the frontmatter block."""
    import re
    return re.sub(r"^---\s*\n.*?\n---\s*\n", "", content, count=1, flags=re.DOTALL).strip()


def _iter_skill_files():
    """Yield (category, name, path) for every SKILL.md in Hermes skill dirs."""
    for base_dir, is_bundled in [
        (_HERMES_HOME / "skills", False),
        (_HERMES_HOME / "hermes-agent" / "skills", True),
    ]:
        if not base_dir.exists():
            continue
        # Flat .md files: ~/.hermes/skills/my-skill.md
        for f in base_dir.glob("*.md"):
            if f.name.startswith("_"):
                continue
            yield ("", f.stem, f)
        # Directory-based skills: ~/.hermes/skills/category/skill-name/SKILL.md
        for skill_dir in base_dir.rglob("SKILL.md"):
            parts = skill_dir.relative_to(base_dir).parts
            if len(parts) == 2:
                yield ("", parts[0], skill_dir)
            elif len(parts) == 3:
                yield (parts[0], parts[1], skill_dir)


@app.get("/api/hermes/skills")
async def list_hermes_skills():
    """List all Hermes skills with metadata parsed from frontmatter."""
    skills = []
    seen = set()
    for category, name, path in _iter_skill_files():
        if name in seen:
            continue
        seen.add(name)
        try:
            content = path.read_text(errors="replace")
            fm = _parse_skill_frontmatter(content)
            skills.append({
                "name": fm.get("name") or name,
                "description": fm.get("description") or "",
                "category": category or "",
                "tools": fm.get("tools") or [],
                "platforms": fm.get("platforms") or [],
                "file_path": str(path),
            })
        except Exception:
            continue
    skills.sort(key=lambda s: (s["category"], s["name"]))
    return {"skills": skills, "total": len(skills)}


@app.get("/api/hermes/skills/{skill_name}")
async def get_hermes_skill(skill_name: str):
    """Return full content of a named skill."""
    for _category, name, path in _iter_skill_files():
        if name == skill_name:
            try:
                content = path.read_text(errors="replace")
                fm = _parse_skill_frontmatter(content)
                body = _skill_body(content)
                return {"name": name, "frontmatter": fm, "body": body, "raw": content, "path": str(path)}
            except Exception as e:
                raise HTTPException(500, f"Failed to read skill: {e}")
    raise HTTPException(404, f"Skill '{skill_name}' not found")


@app.get("/api/hermes/sessions")
async def list_hermes_sessions():
    """List recent Hermes conversation sessions."""
    sessions_dir = _HERMES_HOME / "sessions"
    sessions = []
    if not sessions_dir.exists():
        return {"sessions": [], "total": 0}
    for f in sorted(sessions_dir.glob("*.json"), key=lambda p: p.stat().st_mtime, reverse=True)[:100]:
        try:
            import json as _json
            data = _json.loads(f.read_text(errors="replace"))
            messages = data.get("messages") or data.get("turns") or []
            # Find first user message for a title preview
            first_user = next(
                (m.get("content") or "" for m in messages if (m.get("role") or "") == "user"),
                ""
            )
            title = (first_user[:80] + "…") if len(first_user) > 80 else first_user
            sessions.append({
                "id": f.stem,
                "title": title or f.stem,
                "created_at": data.get("created_at") or data.get("timestamp") or "",
                "message_count": len(messages),
                "model": data.get("model") or "",
                "file_path": str(f),
            })
        except Exception:
            continue
    return {"sessions": sessions, "total": len(sessions)}


@app.get("/api/hermes/plugins")
async def list_hermes_plugins():
    """List all installed Hermes plugins (user + bundled) from plugin.yaml manifests."""
    import yaml as _yaml
    plugins = []
    seen = set()
    for plugins_dir in [
        _HERMES_HOME / "plugins",
        _HERMES_HOME / "hermes-agent" / "plugins",
    ]:
        if not plugins_dir.exists():
            continue
        for manifest in plugins_dir.rglob("plugin.yaml"):
            try:
                data = _yaml.safe_load(manifest.read_text()) or {}
                name = data.get("name") or manifest.parent.name
                if name in seen:
                    continue
                seen.add(name)
                plugins.append({
                    "name": name,
                    "version": data.get("version") or "",
                    "kind": data.get("kind") or "standalone",
                    "description": data.get("description") or "",
                    "author": data.get("author") or "",
                    "platforms": data.get("platforms") or [],
                    "provides_tools": data.get("provides_tools") or [],
                    "path": str(manifest.parent),
                })
            except Exception:
                continue
    plugins.sort(key=lambda p: p["name"])
    return {"plugins": plugins, "total": len(plugins)}


# ── Plan Dev ──────────────────────────────────────────────────────────────────

def _strip_json_fence(text: str) -> str:
    t = text.strip()
    if t.startswith("```"):
        lines = t.splitlines()
        if lines[0].startswith("```"):
            lines = lines[1:]
        if lines and lines[-1].strip() == "```":
            lines = lines[:-1]
        t = "\n".join(lines).strip()
    return t


def _plan_row(d: dict) -> dict:
    for field in ("clarifications", "phases", "queued_task_ids"):
        if isinstance(d.get(field), str):
            try: d[field] = json.loads(d[field])
            except Exception: pass
        if d.get(field) is None:
            d[field] = []
    if isinstance(d.get("metadata"), str):
        try: d["metadata"] = json.loads(d["metadata"])
        except Exception: pass
    if d.get("metadata") is None:
        d["metadata"] = {}
    for f in ("id", "project_id"):
        if d.get(f) is not None:
            d[f] = str(d[f])
    return d


class PlanCreateRequest(BaseModel):
    raw_prompt: str
    project_id: UUID | None = None
    title: str | None = None


class PlanUpdateRequest(BaseModel):
    raw_prompt: str | None = None
    title: str | None = None
    status: str | None = None
    task_type: str | None = None
    clarifications: list | None = None
    phases: list | None = None
    metadata: dict | None = None
    project_id: UUID | None = None


class PhaseEnhanceRequest(BaseModel):
    phase_id: str


class PlanQueueRequest(BaseModel):
    phase_ids: list[str]
    project_id: UUID


_JSONB_PLAN_FIELDS = {"clarifications", "phases", "metadata", "queued_task_ids"}

_ANALYZE_SYSTEM = (
    "You are a technical planning specialist. Analyse the user's task prompt and return JSON only.\n\n"
    "Output structure (pure JSON, no markdown fences):\n"
    '{"task_type":"coding","complexity":"high","suggested_tools":["read_file","write_file"],'
    '"suggested_skills":["skill-builder"],'
    '"questions":[{"id":"q1","question":"What is the target project/directory?","hint":"Helps route to the right service"}]}\n\n'
    "task_type options: coding | research | ui | content | overnight\n"
    "Generate 3-5 targeted questions that will meaningfully improve the resulting plan.\n"
    "Output pure JSON only — no markdown, no fences."
)

_GENERATE_SYSTEM = (
    "You are a senior implementation planner. Create a detailed, actionable plan broken into 3-8 phases.\n\n"
    "Output pure JSON only (no markdown fences):\n"
    '{"refined_prompt":"Polished 1-2 sentence goal summary","phases":['
    '{"id":"phase_1","title":"Phase 1: Architecture","description":"What this phase achieves",'
    '"steps":["Specific step one","Specific step two"],'
    '"tools":["read_file","write_file"],"hardware_req":"llm_31b",'
    '"notes":"Important reminders / edge cases","estimated_minutes":30}]}\n\n'
    "hardware_req options: llm_31b (reasoning/orchestration), llm_code_32b (code writing), "
    "llm_26b (content/polish), llm_8b (review/audit). Steps must be specific and actionable."
)

_ENHANCE_SYSTEM = (
    "You are a detail-oriented technical planner. Enhance this implementation phase by:\n"
    "1. Adding more granular, specific steps\n"
    "2. Adding important reminders and edge cases\n"
    "3. Improving notes with pitfall warnings\n"
    "4. Verifying tool suggestions are appropriate\n\n"
    "Output ONLY the enhanced phase as pure JSON (same structure as input). No markdown fences."
)


@app.post("/api/plans", status_code=201)
async def create_plan(req: PlanCreateRequest, conn=Depends(db.get_db_conn)):
    row = await conn.fetchrow(
        "INSERT INTO grid.plans (raw_prompt, project_id, title) VALUES ($1, $2, $3) RETURNING *",
        req.raw_prompt, req.project_id, req.title,
    )
    return _plan_row(dict(row))


@app.get("/api/plans")
async def list_plans(conn=Depends(db.get_db_conn)):
    rows = await conn.fetch("SELECT * FROM grid.plans ORDER BY updated_at DESC LIMIT 100")
    return [_plan_row(dict(r)) for r in rows]


@app.get("/api/plans/{plan_id}")
async def get_plan(plan_id: UUID, conn=Depends(db.get_db_conn)):
    row = await conn.fetchrow("SELECT * FROM grid.plans WHERE id = $1", plan_id)
    if not row:
        raise HTTPException(404, "Plan not found")
    return _plan_row(dict(row))


@app.put("/api/plans/{plan_id}")
async def update_plan(plan_id: UUID, req: PlanUpdateRequest, conn=Depends(db.get_db_conn)):
    fields: dict = {}
    if req.raw_prompt is not None:     fields["raw_prompt"] = req.raw_prompt
    if req.title is not None:          fields["title"] = req.title
    if req.status is not None:         fields["status"] = req.status
    if req.task_type is not None:      fields["task_type"] = req.task_type
    if req.project_id is not None:     fields["project_id"] = req.project_id
    if req.clarifications is not None: fields["clarifications"] = json.dumps(req.clarifications)
    if req.phases is not None:         fields["phases"] = json.dumps(req.phases)
    if req.metadata is not None:       fields["metadata"] = json.dumps(req.metadata)
    if not fields:
        row = await conn.fetchrow("SELECT * FROM grid.plans WHERE id = $1", plan_id)
        return _plan_row(dict(row)) if row else HTTPException(404, "Plan not found")
    set_sql = ", ".join(
        f"{k} = ${i + 2}{'::jsonb' if k in _JSONB_PLAN_FIELDS else ''}"
        for i, k in enumerate(fields)
    )
    row = await conn.fetchrow(
        f"UPDATE grid.plans SET {set_sql} WHERE id = $1 RETURNING *",
        plan_id, *fields.values(),
    )
    if not row:
        raise HTTPException(404, "Plan not found")
    return _plan_row(dict(row))


@app.delete("/api/plans/{plan_id}", status_code=200)
async def delete_plan(plan_id: UUID, conn=Depends(db.get_db_conn)):
    await conn.execute("DELETE FROM grid.plans WHERE id = $1", plan_id)
    return {"ok": True}


@app.post("/api/plans/{plan_id}/analyze")
async def analyze_plan(plan_id: UUID, conn=Depends(db.get_db_conn)):
    row = await conn.fetchrow("SELECT raw_prompt FROM grid.plans WHERE id = $1", plan_id)
    if not row:
        raise HTTPException(404, "Plan not found")

    fallback_questions = [
        {"id": "q1", "question": "What is the target project or directory?", "hint": ""},
        {"id": "q2", "question": "Are there specific constraints or requirements?", "hint": ""},
        {"id": "q3", "question": "Should this run overnight or is it a quick targeted change?", "hint": ""},
    ]
    try:
        from systemOS.llm import complete
        text = await complete(
            messages=[{"role": "user", "content": row["raw_prompt"]}],
            system=_ANALYZE_SYSTEM,
            model="gemma4-moe:latest",
        )
        data = json.loads(_strip_json_fence(text))
        questions = data.get("questions", fallback_questions)
        meta = {
            "task_type": data.get("task_type", "coding"),
            "complexity": data.get("complexity", "medium"),
            "suggested_tools": data.get("suggested_tools", []),
            "suggested_skills": data.get("suggested_skills", []),
        }
    except Exception as e:
        logger.warning("[Plans] Analyze LLM failed, using fallback: %s", e)
        questions = fallback_questions
        meta = {"task_type": "coding", "complexity": "medium", "suggested_tools": [], "suggested_skills": []}

    clarifications = [
        {"id": q["id"], "question": q["question"], "hint": q.get("hint", ""), "answer": ""}
        for q in questions
    ]
    await conn.execute(
        "UPDATE grid.plans SET task_type=$1, metadata=$2::jsonb, clarifications=$3::jsonb, status='questioning' WHERE id=$4",
        meta["task_type"], json.dumps(meta), json.dumps(clarifications), plan_id,
    )
    return {"task_type": meta["task_type"], "complexity": meta.get("complexity"), "questions": questions, "metadata": meta}


@app.post("/api/plans/{plan_id}/generate")
async def generate_plan(plan_id: UUID, conn=Depends(db.get_db_conn)):
    row = await conn.fetchrow("SELECT * FROM grid.plans WHERE id = $1", plan_id)
    if not row:
        raise HTTPException(404, "Plan not found")
    plan = _plan_row(dict(row))

    qa = "\n".join(
        f"Q: {c['question']}\nA: {c.get('answer') or '(not answered)'}"
        for c in plan["clarifications"]
    )
    user_msg = f"Task: {plan['raw_prompt']}\n\nClarifications:\n{qa}" if qa else f"Task: {plan['raw_prompt']}"

    try:
        from systemOS.llm import complete
        text = await complete(
            messages=[{"role": "user", "content": user_msg}],
            system=_GENERATE_SYSTEM,
            model="gemma4:31b-it-q8_0",
        )
        data = json.loads(_strip_json_fence(text))
    except Exception as e:
        logger.error("[Plans] Generate failed: %s", e)
        raise HTTPException(500, f"Plan generation failed: {e}")

    phases = data.get("phases", [])
    for p in phases:
        p["checked"] = True
        p.setdefault("steps", [])
        p.setdefault("tools", [])
        p.setdefault("notes", "")
        p.setdefault("estimated_minutes", 0)

    refined = data.get("refined_prompt", plan["raw_prompt"])
    title = refined[:120] if refined else plan.get("title")

    await conn.execute(
        "UPDATE grid.plans SET phases=$1::jsonb, status='planned', title=$2 WHERE id=$3",
        json.dumps(phases), title, plan_id,
    )
    return {"refined_prompt": refined, "phases": phases}


@app.post("/api/plans/{plan_id}/enhance-phase")
async def enhance_phase(plan_id: UUID, req: PhaseEnhanceRequest, conn=Depends(db.get_db_conn)):
    row = await conn.fetchrow("SELECT * FROM grid.plans WHERE id = $1", plan_id)
    if not row:
        raise HTTPException(404, "Plan not found")
    plan = _plan_row(dict(row))

    phase = next((p for p in plan["phases"] if p.get("id") == req.phase_id), None)
    if not phase:
        raise HTTPException(404, f"Phase '{req.phase_id}' not found")

    try:
        from systemOS.llm import complete
        user_msg = f"Phase to enhance:\n{json.dumps(phase, indent=2)}\n\nOverall task: {plan['raw_prompt']}"
        text = await complete(
            messages=[{"role": "user", "content": user_msg}],
            system=_ENHANCE_SYSTEM,
            model="gemma4:31b-it-q8_0",
        )
        enhanced = json.loads(_strip_json_fence(text))
    except Exception as e:
        logger.error("[Plans] Enhance phase failed: %s", e)
        raise HTTPException(500, f"Phase enhancement failed: {e}")

    enhanced["id"] = req.phase_id
    enhanced["checked"] = phase.get("checked", True)
    enhanced.setdefault("steps", [])
    enhanced.setdefault("tools", [])
    enhanced.setdefault("notes", "")

    new_phases = [enhanced if p.get("id") == req.phase_id else p for p in plan["phases"]]
    await conn.execute(
        "UPDATE grid.plans SET phases=$1::jsonb WHERE id=$2",
        json.dumps(new_phases), plan_id,
    )
    return {"phase": enhanced, "phases": new_phases}


@app.post("/api/plans/{plan_id}/queue")
async def queue_plan_phases(plan_id: UUID, req: PlanQueueRequest, conn=Depends(db.get_db_conn)):
    row = await conn.fetchrow("SELECT * FROM grid.plans WHERE id = $1", plan_id)
    if not row:
        raise HTTPException(404, "Plan not found")
    plan = _plan_row(dict(row))

    selected = [p for p in plan["phases"] if p.get("id") in req.phase_ids]
    if not selected:
        raise HTTPException(400, "No matching phases found")

    task_ids: list[str] = []
    deps: list[str] = []

    for phase in selected:
        payload = {
            "prompt": f"{phase.get('title', '')}: {phase.get('description', '')}",
            "steps": phase.get("steps", []),
            "tools": phase.get("tools", []),
            "notes": phase.get("notes", ""),
            "phase_title": phase.get("title", ""),
            "plan_id": str(plan_id),
            "phase_id": phase.get("id", ""),
        }
        canonical = json.dumps(payload, sort_keys=True, ensure_ascii=False)
        task_row = await conn.fetchrow(
            """
            INSERT INTO grid.grid_tasks
                (project_id, hardware_req, priority, payload, dependencies)
            VALUES ($1, $2, 60, $3::jsonb, $4)
            RETURNING id
            """,
            req.project_id, phase.get("hardware_req", "llm_31b"), canonical,
            [str(d) for d in deps],
        )
        task_id = str(task_row["id"])
        task_ids.append(task_id)
        deps = [task_id]

    await conn.execute(
        "UPDATE grid.plans SET status='queued', queued_task_ids=$1::jsonb WHERE id=$2",
        json.dumps(task_ids), plan_id,
    )
    sse_broker.broadcast("plan_queued", {"plan_id": str(plan_id), "task_count": len(task_ids)})
    return {"ok": True, "task_ids": task_ids}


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


# ── Serve React UI (catch-all — must be last so /api/* routes win) ────────────

_dist = Path(__file__).parent.parent / "grid-ui" / "dist"

if _dist.exists():
    app.mount("/assets", StaticFiles(directory=str(_dist / "assets")), name="assets")

    @app.get("/{full_path:path}", include_in_schema=False)
    async def serve_spa(full_path: str):
        file = _dist / full_path
        if file.exists() and file.is_file():
            return FileResponse(str(file))
        return FileResponse(
            str(_dist / "index.html"),
            headers={
                "Cache-Control": "no-store, no-cache, must-revalidate, max-age=0",
                "Pragma": "no-cache",
                "Expires": "0"
            }
        )
