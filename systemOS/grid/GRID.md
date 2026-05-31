# systemOS Grid — Full Reference

The Grid is the distributed task queue and LLM job orchestration layer for the entire systemOS ecosystem. Any OS service (researchOS, nnlos, prismaOS, healthOS) can submit work to the Grid and have it executed on the right hardware by the right model, without knowing which physical machine picks it up.

---

## Table of Contents

1. [Overview](#1-overview)
2. [Component Map](#2-component-map)
3. [Database Schema](#3-database-schema)
4. [Hub — API Server](#4-hub--api-server)
5. [Dispatcher — Background Scheduler](#5-dispatcher--background-scheduler)
6. [Worker — Task Executor](#6-worker--task-executor)
7. [Hardware Affinity](#7-hardware-affinity)
8. [UI Coder Agent](#8-ui-coder-agent)
9. [Frontend Dashboard](#9-frontend-dashboard)
10. [End-to-End Task Lifecycle](#10-end-to-end-task-lifecycle)
11. [Plan Dev Workflow](#11-plan-dev-workflow)
12. [Environment Variables](#12-environment-variables)
13. [Running the System](#13-running-the-system)

---

## 1. Overview

### What is it?

The Grid is a **hub-and-spoke distributed task queue** backed by PostgreSQL. Producers (any code anywhere) push tasks via HTTP. Workers (daemons running on each machine) atomically claim and execute tasks, then write results back. The Hub is the single source of truth — it owns the queue, broadcasts real-time events, and exposes the REST API that both producers and the web UI talk to.

### Why does it exist?

Running large language models on heterogeneous hardware is the core problem. A `gemma4:31b` job needs 34 GB VRAM and belongs on the Mac M1 Max. A `FLUX-schnell` image generation job needs a GPU. A fast classification job can run on CPU only. The Grid routes each task to a node that can actually serve it, manages VRAM preemption when queues burst, and prevents any task from getting permanently stuck (failover, priority aging, dead-node requeuing all run automatically).

### Key design principles

- **Hardware affinity over hardcoded routing** — tasks carry a `hardware_req` tag; workers advertise their capabilities; the match is database-driven, not config-driven.
- **Atomic claiming** — `FOR UPDATE SKIP LOCKED` prevents two workers ever running the same task.
- **Event-driven wakeups** — PostgreSQL `LISTEN/NOTIFY` wakes idle workers the instant a task arrives; no polling overhead.
- **DAG dependencies** — tasks can declare `dependencies: UUID[]`; a task will not be claimed until all its dependencies are `COMPLETED`.
- **Deduplication** — if the same payload is already `PENDING/LOCKED/RUNNING`, enqueue silently returns the existing task ID instead of creating a duplicate.

---

## 2. Component Map

| File | Role | Talks to |
|------|------|----------|
| `grid/hub.py` | FastAPI server — owns queue state, REST API, SSE broker | PostgreSQL, dispatcher (background), workers (HTTP), UI (SSE) |
| `grid/dispatcher.py` | APScheduler background jobs — failover, burst, aging, analytics | PostgreSQL, SSE broker |
| `grid/worker.py` | Task daemon — one per hardware node | Hub (HTTP), PostgreSQL, Hermes Gateway, Ollama |
| `grid/capabilities.py` | VRAM → `hardware_req` mapping | Worker (startup), Hub (categories) |
| `grid/schema.sql` | PostgreSQL DDL — all tables, indexes, triggers, seed data | (applied once; all components depend on it) |
| `grid/db.py` | asyncpg connection pool singleton | Hub, Worker |
| `agents/ui_coder.py` | React/TS code-gen agent | Worker (called for `web_designer` tasks), Ollama, filesystem |
| `grid-ui/` | React monitoring dashboard | Hub via REST + SSE |

### How they connect at runtime

```
┌─────────────┐   POST /api/tasks/enqueue    ┌─────────────────────────────┐
│  Any caller  │ ─────────────────────────► │          hub.py             │
│ (OS service) │                             │  FastAPI  port 8600         │
└─────────────┘                             │                             │
                                            │  ┌─────────────────────┐   │
┌─────────────┐   GET /api/stream/events    │  │  dispatcher.py      │   │
│  grid-ui    │ ◄──────── SSE ────────────  │  │  APScheduler jobs   │   │
│  port 5173  │                             │  └─────────────────────┘   │
└─────────────┘                             │            │                │
                                            │    pg_notify / asyncpg      │
                                            └────────────┼────────────────┘
                                                         │
                                               ┌─────────▼──────────┐
                                               │   PostgreSQL 5433  │
                                               │   grid.* schema    │
                                               └─────────▲──────────┘
                                                         │
                             ┌───────────────────────────┼──────────────┐
                             │           worker.py        │              │
                             │   (one per hardware node)  │              │
                             │                            │              │
                             │  claim → execute → write   │              │
                             │  results                   │              │
                             │                            │              │
                             │  ┌──────────────────────┐  │              │
                             │  │ Hermes Gateway       │  │              │
                             │  │ http://localhost:8010│  │              │
                             │  └──────────────────────┘  │              │
                             │  ┌──────────────────────┐  │              │
                             │  │ Ollama               │  │              │
                             │  │ (local or Tailscale) │  │              │
                             │  └──────────────────────┘  │              │
                             └────────────────────────────┘              │
                                                                         │
                             ┌───────────────────────────────────────────┘
                             │  ui_coder.py (called inline by worker)
                             │  web_designer tasks only
                             └───────────────────────────────────────────
```

---

## 3. Database Schema

Schema lives in `grid/schema.sql`. Apply with:

```bash
psql -U daniel -h localhost -p 5433 -d systemos -f systemOS/grid/schema.sql
```

### Enums

```sql
task_status: PENDING | LOCKED | RUNNING | COMPLETED | FAILED | BLOCKED
node_status:  IDLE    | BUSY   | OFFLINE | PREEMPTED
```

### Tables

#### `grid.projects`

Logical groupings for tasks. One project per application (e.g., `nnl-inventory`, `prisma-candles`).

| Column | Type | Notes |
|--------|------|-------|
| `id` | TEXT PK | e.g. `"nnl-inventory"` |
| `name` | TEXT | Display name |
| `category` | TEXT | Default category for tasks in this project |
| `is_paused` | BOOL | If true, no new tasks claimed for this project |
| `created_at` | TIMESTAMPTZ | |

#### `grid.categories`

Routing configuration for each task type. Controls which model and how many retries.

| Column | Type | Notes |
|--------|------|-------|
| `category` | TEXT PK | e.g. `"coding"`, `"image_gen"` |
| `system_prompt` | TEXT | Instruction prefix injected by worker |
| `affinity_hardware` | TEXT | `hardware_req` this category defaults to |
| `max_retries` | INT | Default 3 |
| `updated_at` | TIMESTAMPTZ | |

Default categories seeded: `reasoning`, `coding`, `image_gen`, `creative_copy`, `hermes_agent`, `web_designer`

#### `grid.nodes`

Registered worker machines. Updated by worker heartbeats.

| Column | Type | Notes |
|--------|------|-------|
| `id` | TEXT PK | e.g. `"mac_studio_64gb"` |
| `ollama_url` | TEXT | Ollama endpoint on this node |
| `capabilities` | JSONB | Array of `hardware_req` strings this node can serve |
| `current_status` | `node_status` | IDLE / BUSY / OFFLINE / PREEMPTED |
| `last_ping` | TIMESTAMPTZ | Set on each `POST /api/nodes/ping` |
| `created_at` | TIMESTAMPTZ | |

#### `grid.grid_tasks`

The main queue. Every piece of work passes through this table.

| Column | Type | Notes |
|--------|------|-------|
| `id` | UUID PK | Auto-generated |
| `project_id` | TEXT FK → projects | |
| `status` | `task_status` | State machine: see lifecycle section |
| `priority` | INT | 1–100, higher = claimed first |
| `hardware_req` | TEXT | Tag matched against node capabilities |
| `target_model` | TEXT | Optional override (bypasses category default) |
| `payload` | JSONB | Task input — prompt, params, pipeline config |
| `payload_hash` | TEXT | SHA-256 of payload, used for dedup index |
| `dependencies` | UUID[] | Task IDs that must be COMPLETED before this can be claimed |
| `results` | JSONB | Written on completion: output, metrics, file paths |
| `error_log` | TEXT | Written on failure |
| `node_id` | TEXT FK → nodes | Set when LOCKED |
| `created_at` | TIMESTAMPTZ | |
| `updated_at` | TIMESTAMPTZ | Auto-updated by trigger |

Key indexes:
- `idx_grid_tasks_dedup` — UNIQUE on `(payload_hash)` WHERE `status IN ('PENDING','LOCKED','RUNNING')` — prevents duplicate active tasks
- `idx_grid_tasks_claim` — on `(status, priority DESC, created_at ASC)` — speeds up the worker's claim query
- `idx_grid_tasks_deps` — GIN on `dependencies` — fast containment checks during DAG walks

#### `grid.grid_analytics`

Daily aggregate rollups produced by the dispatcher.

| Column | Type | Notes |
|--------|------|-------|
| `id` | SERIAL PK | |
| `date` | DATE | Rollup date (UNIQUE per hardware_req+date) |
| `hardware_req` | TEXT | e.g. `"llm_31b"` |
| `tasks_completed` | INT | |
| `tasks_failed` | INT | |
| `avg_duration_ms` | FLOAT | Average wall-clock time across completed tasks |
| `burst_overrides` | INT | Times GLOBAL_BATCH_OVERRIDE fired for this hardware_req |

#### `grid.plans`

AI-assisted planning artifacts. Each plan is a multi-stage document that eventually becomes tasks.

| Column | Type | Notes |
|--------|------|-------|
| `id` | UUID PK | |
| `title` | TEXT | Short description |
| `raw_prompt` | TEXT | The original user request |
| `status` | TEXT | `drafting` → `questioning` → `planned` → `reviewing` → `queued` |
| `clarifications` | JSONB | Array of `{question, answer}` objects |
| `phases` | JSONB | Array of `PlanPhase` objects (see Plan Dev section) |
| `metadata` | JSONB | `{complexity, suggested_tools, suggested_skills}` |
| `project_id` | TEXT | Target project |
| `queued_task_ids` | UUID[] | Populated after queueing phases |
| `created_at` / `updated_at` | TIMESTAMPTZ | |

### Triggers

- `grid_task_notify` — fires `pg_notify('task_channel', task_id)` on INSERT where `status = 'PENDING'`, waking idle workers
- `grid_task_updated_at` — auto-updates `updated_at` on every row change in `grid_tasks`
- `grid_plan_updated_at` — same for `grid.plans`

---

## 4. Hub — API Server

**File:** `grid/hub.py`  
**Port:** `8600`  
**Framework:** FastAPI + asyncpg

The hub is stateless at the application level — all queue state lives in PostgreSQL. The hub also runs the SSE broker that fans out database events to all connected web clients.

### Startup (lifespan)

1. Create asyncpg connection pool (min 2, max 10 connections)
2. Start dispatcher (APScheduler)
3. Launch `pg_event_listener()` background task — listens on `task_channel` pg_notify and fans events to SSE clients
4. On shutdown: cancel listener, close pool

### SSE Stream

```
GET /api/stream/events
```

Keeps an HTTP connection open and pushes events as they occur. The frontend (`App.tsx`) connects once on load and keeps this open for the session lifetime.

| Event type | Trigger | Payload |
|------------|---------|---------|
| `task_updated` | Any `grid_tasks` state change | `{task_id}` |
| `node_log` | Worker POSTs a log line | `{node_id, message, level}` |
| `categories_updated` | Category saved via API | `{}` |
| `override_triggered` | Dispatcher fires burst | `{hardware_req}` |
| `plan_queued` | Plan phases converted to tasks | `{plan_id, task_ids[]}` |

### Task Queue Endpoints

| Method | Path | Description |
|--------|------|-------------|
| `POST` | `/api/tasks/enqueue` | Create task. Body: `{project_id, hardware_req, priority?, payload, dependencies?, target_model?}`. Returns existing task ID if duplicate detected. |
| `GET` | `/api/tasks/list` | List tasks. Query params: `status`, `hardware_req`, `project_id`, `limit` (default 200). |
| `POST` | `/api/tasks/{id}/bump` | Increase priority by 10 (capped at 100). |
| `POST` | `/api/tasks/{id}/kill` | Force transition PENDING/LOCKED/RUNNING → FAILED. |
| `POST` | `/api/tasks/{id}/requeue` | Reset FAILED/BLOCKED → PENDING. |
| `GET` | `/api/tasks/{id}/deps` | Walk dependency DAG recursively (max depth 10). Returns tree of task nodes. |

### Node Registry Endpoints

| Method | Path | Description |
|--------|------|-------------|
| `POST` | `/api/nodes/ping` | Worker heartbeat. Body: `{node_id, ollama_url, capabilities[]}`. Creates or updates node row; sets `last_ping = now()`. |
| `GET` | `/api/nodes/` | List all nodes with current status, capabilities, last_ping. |
| `POST` | `/api/nodes/{node_id}/log` | Workers post log lines here. Immediately broadcast to SSE as `node_log` event. |

### Queue Stats

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/api/queue/depth` | Returns counts grouped by `(hardware_req, status)`. Used by Overview tab and Overrides tab. |

### Category Configuration

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/api/categories` | List all category settings. |
| `POST` | `/api/categories` | Save one category. Body: `{category, system_prompt, affinity_hardware, max_retries}`. Broadcasts `categories_updated` SSE event. |

### Plan Dev Endpoints

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/api/plans` | List all plans. |
| `POST` | `/api/plans` | Create plan. Body: `{raw_prompt, project_id, title?}`. Status starts `drafting`. |
| `PUT` | `/api/plans/{id}` | Update `raw_prompt`, `clarifications`, or `phases`. |
| `DELETE` | `/api/plans/{id}` | Delete plan. |
| `POST` | `/api/plans/{id}/analyze` | LLM analyzes prompt → generates clarification questions. Transitions to `questioning`. |
| `POST` | `/api/plans/{id}/generate` | LLM reads Q&A answers → generates phase list. Transitions to `planned`. |
| `POST` | `/api/plans/{id}/enhance-phase` | LLM deepens a single phase (more granular steps). Body: `{phase_index}`. |
| `POST` | `/api/plans/{id}/queue` | Converts selected phases into `grid_tasks` with dependencies. Transitions to `queued`. Broadcasts `plan_queued` SSE. |

### Hermes Agent Endpoints

| Method | Path | Description |
|--------|------|-------------|
| `POST` | `/api/hermes/refine` | Decompose a raw command into phases with hardware affinity tags. |
| `GET` | `/api/hermes/soul` | Read `~/.hermes/SOUL.md` (agent personality). |
| `POST` | `/api/hermes/soul` | Overwrite `~/.hermes/SOUL.md`. Body: `{content}`. |
| `GET` | `/api/hermes/skills` | List all skills (YAML frontmatter parsed). |
| `GET` | `/api/hermes/skills/{name}` | Fetch a skill's full body. |
| `GET` | `/api/hermes/sessions` | List recent conversation sessions. |
| `GET` | `/api/hermes/plugins` | List installed plugins (bundled + user). |

### UI Generation Endpoints

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/api/ui/outputs` | List generated UI projects in `sops/ui_vault/outputs/`. |
| `GET` | `/api/ui/outputs/{project_name}/App.tsx` | Retrieve generated React code for a project. |

---

## 5. Dispatcher — Background Scheduler

**File:** `grid/dispatcher.py`

Runs as a background coroutine inside the hub process (started in lifespan). Uses APScheduler with the asyncio backend.

### Job: `check_burst_conditions` — every 60 seconds

Queries the count of PENDING `gpu_diffusion` tasks. If it exceeds `BURST_THRESHOLD` (env `GTQ_BURST_THRESHOLD`, default 25), fires a `GLOBAL_BATCH_OVERRIDE` pg_notify. This signal tells workers to preempt their current task, drain the GPU queue, then resume. Tracks burst count per hardware_req in `_daily_burst_overrides`; resets hourly.

### Job: `prune_stale_nodes_and_tasks` — every 60 seconds

Two-step failover:
1. Any node whose `last_ping` is more than 5 minutes old → status set to `OFFLINE`
2. Any task that is `LOCKED` or `RUNNING` on an OFFLINE node → reset to `PENDING` with `node_id = NULL`

This ensures tasks never get permanently stranded if a worker crashes or loses network.

### Job: `age_priorities` — every 15 minutes

Increments priority by 1 for every `PENDING` task older than 12 hours. Capped at 100. Prevents low-priority tasks from starving indefinitely when higher-priority work keeps arriving.

### Job: `rollup_grid_analytics` — every 60 minutes

Aggregates the last hour of completed/failed tasks by `hardware_req` into `grid.grid_analytics` (upsert by date + hardware_req). Also mirrors stats to the legacy `workspace_analytics` table for any dashboards using that schema.

---

## 6. Worker — Task Executor

**File:** `grid/worker.py`

A long-running daemon. One instance per hardware node. Connects to PostgreSQL directly and to the hub via HTTP.

### Startup sequence

1. Read `NODE_ID`, `NODE_VRAM_GB` from environment
2. Call `build_capabilities(vram_gb)` → list of supported `hardware_req` tags
3. `POST /api/nodes/ping` → register with hub
4. Start `listen_for_overrides()` background task
5. Enter `worker_loop()`

### `claim_task(conn, caps)` — atomic PENDING → LOCKED

```sql
SELECT id, ... FROM grid.grid_tasks
WHERE status = 'PENDING'
  AND hardware_req = ANY($1)           -- matches this node's capabilities
  AND (                                -- dependency DAG check
    array_length(dependencies, 1) IS NULL OR
    NOT EXISTS (
      SELECT 1 FROM grid.grid_tasks d
      WHERE d.id = ANY(t.dependencies)
        AND d.status != 'COMPLETED'
    )
  )
ORDER BY priority DESC, created_at ASC
LIMIT 1
FOR UPDATE SKIP LOCKED                 -- prevents race conditions
```

On success: updates the row to `LOCKED`, sets `node_id = this node`, returns the task. If another worker beats this node to the same row, `SKIP LOCKED` causes the query to skip it and try the next eligible task.

### `execute_task(task, pool)` — category router

| Task project category | Handler |
|-----------------------|---------|
| `web_designer` | `run_ui_coder_task(task, pool)` in `agents/ui_coder.py` |
| everything else | `execute_hermes_agent_task(task, pool, category)` |

### `execute_hermes_agent_task(task, pool, category)`

**Step 1:** Transition `LOCKED → RUNNING`

**Step 2:** Try to connect to Hermes Gateway (`HERMES_GATEWAY_URL`, default `http://localhost:8010`).

**Real mode** (gateway reachable):
- POST task payload to gateway → receive `session_id`
- Poll `GET /api/session/{session_id}/status` every 2 seconds
- Stream `agent_logs` and `memories` to task row in DB as they arrive
- On completion: write final results JSON, transition `RUNNING → COMPLETED`

**Fallback simulation** (gateway unreachable):
- Generates 6 synthetic workflow steps to simulate a multi-model pipeline (gemma4:31b planning → list_dir → nnl-coder code generation → gemma4:26b refinement → build → gemma4:8b audit)
- Each step pauses 4 seconds
- Writes synthetic results JSON

**Results shape** (written to `grid_tasks.results`):
```json
{
  "output": "...",
  "agent_logs": [
    { "step": "planning", "model": "gemma4:31b", "tokens": 512, "duration_ms": 4200 }
  ],
  "memories": ["remembered fact 1", "remembered fact 2"]
}
```

### `listen_for_overrides(pool)` — GLOBAL_BATCH_OVERRIDE handler

Listens on the `override_channel` pg_notify. When a burst override fires, sets `_preempt_flag` and `_preempt_hw` globals. The current task execution can check this flag between steps and save a checkpoint before yielding. (Checkpoint save is a stub — full KV cache binary serialization is not yet implemented.)

### `worker_loop(pool, caps)`

```
Register LISTEN on task_channel
Loop forever:
  Wait for wake event (pg_notify OR 30-second timeout)
  While there is a claimable task:
    claim_task()
    execute_task()
    set wake event (drain remaining queue immediately)
```

---

## 7. Hardware Affinity

**File:** `grid/capabilities.py`

Every task carries a `hardware_req` tag. Every worker advertises which tags it can serve based on available VRAM. The dispatcher only claims tasks matching the intersection.

| `hardware_req` | Min VRAM (GB) | Model | Typical use |
|----------------|--------------|-------|-------------|
| `llm_31b` | 34.0 | `gemma4:31b-it-q8_0` | Orchestration, planning, reasoning |
| `llm_code_32b` | 20.5 | `nnl-coder:latest` | Code generation |
| `llm_26b` | 18.5 | `gemma4:26b` | Refinement, copywriting, content |
| `llm_8b` | 10.0 | `gemma4:latest` | Audit, review, fast classification |
| `gpu_diffusion` | 8.0 | `FLUX-schnell` | Image generation |
| `cpu_only` | 0.0 | — | Embedding, grep, fast lookups |

`build_capabilities(vram_gb)` returns every tag whose `min_vram` ≤ the node's available VRAM. A 64 GB Mac M1 Max serves all six. An 8 GB GPU node serves only `gpu_diffusion` and `cpu_only`.

`model_for_task(hardware_req)` is the reverse lookup: given a tag, returns the model name for that slot. Workers pass this to Ollama when starting inference.

---

## 8. UI Coder Agent

**File:** `agents/ui_coder.py`

Generates production-ready React/TypeScript single-page apps from natural-language descriptions. Called by the worker for any task whose project category is `web_designer`.

### Trigger

Worker routes `web_designer` tasks to `run_ui_coder_task(task, pool)`.

### Payload schema

```json
{
  "prompt": "Build an inventory dashboard with stats cards and a product table",
  "page_type": "dashboard",
  "project_name": "nnl-inventory"
}
```

`page_type` options: `dashboard`, `landing`, `form`, `custom`

### Execution workflow

**Step 1 — Vault selection** (fast model: `gemma4-moe`)

Reads `systemOS/sops/ui_vault/_index.md` (component registry). Feeds component list + user prompt to the fast model, which picks 3–6 most relevant component templates.

Page type hints for default vault files:
- `dashboard` → page_shell, stat_card, data_table, card, badge
- `landing` → nav_bar, hero_section, card, badge
- `form` → page_shell, card, form_row, modal, badge
- `custom` → all available components

**Step 2 — Code generation** (coder model: `nnl-coder:latest`)

System prompt instructs the model to:
- Inline all vault components (no imports — single-file output)
- Use only React hooks (`useState`, `useEffect`, `useCallback`)
- Reference Forest Cream CSS variables (`--c-gold`, `--c-success`, `--c-text-primary`, etc.)
- Include realistic placeholder data
- Output valid TypeScript with interfaces

**Step 3 — Write outputs**

- `App.tsx` → `systemOS/sops/ui_vault/outputs/{project_name}/App.tsx`
- `tokens.css` → copied from `systemOS/sops/ui_vault/_tokens.css`

**Step 4 — Mark complete**

Updates task to `COMPLETED` with results JSON.

### Results schema

```json
{
  "code": "/* full App.tsx content */",
  "css": "/* tokens.css content */",
  "output_path": "/abs/path/to/App.tsx",
  "vault_files_used": ["page_shell.tsx", "stat_card.tsx", "data_table.tsx"],
  "tokens": { "prompt": 512, "completion": 1024, "total": 1536 },
  "model": "nnl-coder:latest",
  "project_name": "nnl-inventory"
}
```

---

## 9. Frontend Dashboard

**Directory:** `grid-ui/`  
**Stack:** React 18, TypeScript, Vite, Tailwind CSS, Lucide icons  
**Dev port:** `5173`  
**API proxy:** `/api/*` → `http://localhost:8600` (configured in `vite.config.ts`)

### Real-time connection

On load, `App.tsx` opens an SSE connection to `/api/stream/events` and keeps it open. All task state changes, node logs, category updates, and override events arrive through this single channel without any manual polling.

### Application state

`App.tsx` owns all shared state and passes callbacks down:
- Queue state: `tasks[]`, `nodes[]`, `queueDepths[]`
- Hermes state: `hermesSkills[]`, `hermesSessions[]`, `hermesPlugins[]`
- Planning state: `plans[]`, `activePlan`
- Config state: `categories[]`, `soulContent`
- UI state: `activeTab`, `selectedTask` (drawer), `nodeLogs` (per-node log arrays)

On SSE `task_updated`: silently re-fetches task list without showing a loading spinner. On `node_log`: appends to the relevant node's log array in state.

### Tab reference

#### `overview` — Fleet Coordinator

Real-time status across all hardware nodes. Shows:
- Fleet stats (nodes online, queue depth, total tokens processed, avg t/s)
- Running tasks strip (clickable pills per active task)
- Node cards with animated SVG VRAM gauge arcs, capability badges, current task, last ping

No dedicated API calls — reads from initial `fetchData()`.

---

#### `tasks` — Task Queue Ledger

Full task table with lifecycle controls.

Columns: Task ID (8-char truncated), Project, Category, Status badge, Priority, Hardware Req, Skills Deployed (from agent logs), Speed (t/s), Total Tokens, Duration

Row actions (conditional on status):
- `PENDING/RUNNING/LOCKED` → Kill (confirm dialog)
- `FAILED/BLOCKED` → Requeue
- `PENDING` → Bump Priority (+10)

Click any row → opens Task Inspector drawer with full payload/results/error JSON.

API calls:
- `GET /api/tasks/list?limit=200`
- `POST /api/tasks/{id}/kill|requeue|bump`

---

#### `consoles` — Live Model Consoles

Per-node terminal panels showing streaming execution logs.

- Color-coded by level: INFO (cyan), SUCCESS (green), WARNING (gold), ERROR (red)
- Timestamp prefix per line
- Auto-scroll to bottom on new logs
- Disconnected nodes shown separately if logs exist but node is offline

Data source: `nodeLogs` state fed by SSE `node_log` events.

---

#### `categories` — Task Routing Config

Edit system prompts, hardware affinity, and retry counts per category. Toggle between view/edit mode inline. Save broadcasts `categories_updated` SSE.

API calls:
- `GET /api/categories`
- `POST /api/categories`

---

#### `soul` — Agent Soul Editor

Edit and save `~/.hermes/SOUL.md` — the Hermes agent's personality and operating context. Large textarea. "Compile & Save" shows a spinner and status feedback.

API calls:
- `GET /api/hermes/soul` (on tab open)
- `POST /api/hermes/soul`

---

#### `skills` — Hermes Skills Library

Two-pane: searchable list on left, skill detail on right. Search by name, description, or category. Detail shows platforms, tools, file path, and full skill body.

API calls:
- `GET /api/hermes/skills`
- `GET /api/hermes/skills/{name}` (on select)

---

#### `sessions` — Session History

Read-only table of Hermes conversation sessions: date, first message (title), model, message count.

API calls:
- `GET /api/hermes/sessions`

---

#### `hermesplugins` — Plugin Registry

Grid of installed plugins (bundled + user). Per card: name, version, kind, description, tools provided, author.

API calls:
- `GET /api/hermes/plugins`

---

#### `plandev` — AI-Assisted Planning

Multi-stage wizard for converting a raw task description into a structured, queued batch of grid tasks. See [Plan Dev Workflow](#11-plan-dev-workflow) for the full flow.

---

#### `overrides` — Emergency Controls

Manual VRAM preemption trigger. "TRIGGER BURST MODE" broadcasts `GLOBAL_BATCH_OVERRIDE`. Shows pending/running/locked counts per hardware type.

API calls:
- `POST /api/override/burst`

---

#### `health` — Health Data Canvas

Personal health platform sub-tabs: Overview (macros, milestones), Biomarkers (blood work table), Nutrition (food log), Training (lift records). Currently uses hardcoded demo data; not wired to healthOS database.

---

#### `instagram` — Instagram Content Canvas

Multi-brand content generation UI (Candles, Car Auctions, Massage Clinic). Copywriter panel + content pipeline drafts. Currently a stub — API calls not yet wired.

---

### Component library

**`CategoryRow.tsx`** — Editable row for one category. Toggle isEditing for view/edit modes. Dropdown for hardware affinity selection.

**`NodeConsole.tsx`** — Terminal panel for one node. Props: `nodeId`, `logs: LogEntry[]`, `nodeStatus`, `tall?`. Color-coded log levels. Auto-scrolls on new entries.

**`GeminiCommandBar.tsx`** — Global command bar at the bottom of the UI. Scope selector (Global Swarm → `hermes_agent`, Health Canvas → `health_pdp`, Instagram Canvas → `web_designer`). Enter to submit → switches to PlanDev tab with prompt pre-filled.

### Type system (`types.ts`)

```typescript
GridTask     — id, project_id, project_name, project_category, status,
               priority, hardware_req, target_model, total_tokens,
               prompt_tokens, completion_tokens, tokens_per_sec,
               duration_ms, error_log, results, node_id

GridNode     — id, ollama_url, capabilities (JSON array),
               current_status, last_ping

QueueDepth   — hardware_req, status, count

HermesSkill  — name, description, category, tools[], platforms[], file_path

HermesSession — id, title, created_at, message_count, model, file_path

HermesPlugin  — name, version, kind, description, author,
                platforms[], provides_tools[], path

Plan          — id, title, raw_prompt, status, task_type,
                clarifications: PlanClarification[],
                phases: PlanPhase[],
                metadata: {complexity?, suggested_tools?, suggested_skills?},
                project_id, queued_task_ids, created_at, updated_at

PlanClarification — question, answer
PlanPhase         — id, title, description, steps[], tools[],
                    hardware_req, notes, checked, estimated_minutes?

CategorySetting   — category, system_prompt, affinity_hardware,
                    max_retries, updated_at?

LogEntry          — text, level: 'INFO'|'SUCCESS'|'WARNING'|'ERROR', timestamp
```

### Helper functions (`helpers.tsx`)

| Function | Returns | Usage |
|----------|---------|-------|
| `getStatusBadge(status)` | Colored JSX badge | Task status in tables |
| `getCapBadge(cap)` | Hardware capability badge | Node capability lists |
| `getTaskSkills(results)` | `string[]` | Parses `agent_logs` for unique skill names |
| `getStepIcon(action)` | Lucide icon | Step icon in task inspector |

---

## 10. End-to-End Task Lifecycle

### State machine

```
         enqueue
            │
         PENDING ◄───────────────────── requeue
            │                                ▲
         claim_task()                        │
        (FOR UPDATE SKIP LOCKED)             │
            │                               │
         LOCKED                          FAILED
            │                               ▲
         RUNNING ───── error ───────────────┘
            │
         execute
            │
        COMPLETED
```

`BLOCKED` = task has unsatisfied dependencies. It stays BLOCKED until all dependency UUIDs reach COMPLETED, after which the next dispatcher cycle (or a pg_notify wake) promotes it to PENDING.

### Step-by-step walk

```
1.  Caller POSTs to POST /api/tasks/enqueue
      hub.py computes SHA-256 of payload
      checks for existing PENDING/LOCKED/RUNNING task with same hash
      if found: returns {task_id: existing_id, deduplicated: true}
      else:      INSERTs new row (status=PENDING)

2.  INSERT triggers grid_task_notify trigger
      → pg_notify('task_channel', task_id)

3.  worker.py is LISTENing on task_channel
      wake event is set

4.  worker_loop calls claim_task()
      FOR UPDATE SKIP LOCKED atomically locks the row
      dependency check: all deps COMPLETED? → yes
      UPDATE status=LOCKED, node_id=this_node

5.  execute_task() routes by category
      web_designer  → ui_coder.run_ui_coder_task()
      anything else → execute_hermes_agent_task()

6.  LOCKED → RUNNING

7.  Task executes (real Hermes gateway or fallback simulation)
      logs stream back via POST /api/nodes/{node_id}/log
      hub broadcasts node_log SSE event
      frontend ConsolesTab receives and renders each line live

8.  On success:
      UPDATE status=COMPLETED, results='{...}'
      pg_notify triggers SSE task_updated event
      frontend App.tsx silently re-fetches task list
      TasksTab row updates without page reload

9.  On error:
      UPDATE status=FAILED, error_log='...'
      same SSE flow

10. Every 60 minutes:
      dispatcher.rollup_grid_analytics()
      aggregates today's completions into grid.grid_analytics
```

---

## 11. Plan Dev Workflow

Plan Dev is a 4-stage wizard in the `plandev` tab that converts a raw text description into a structured batch of grid tasks.

### Stages

```
DEFINE (drafting)
  └─ User writes task description, selects project
  └─ Click "Analyze & Generate Questions"
      POST /api/plans  (creates plan, status=drafting)
      POST /api/plans/{id}/analyze  (LLM → clarification questions, status=questioning)

CLARIFY (questioning)
  └─ User answers each generated question
  └─ Answers saved via PUT /api/plans/{id}
  └─ Click "Generate Plan"
      POST /api/plans/{id}/generate  (LLM → phase list, status=planned)

PLAN (planned / reviewing)
  └─ User reviews phases: edit title, description, steps, notes, hardware_req, tools
  └─ Check/uncheck phases to include in queue
  └─ Optional: "Enhance Phase" → POST /api/plans/{id}/enhance-phase
  └─ Add, remove, reorder phases
  └─ Click "Queue Selected Phases"
      POST /api/plans/{id}/queue  (creates tasks with dependencies, status=queued)
      Broadcasts plan_queued SSE event

QUEUE (queued)
  └─ Confirmation view with task IDs
  └─ Link to Tasks tab to monitor execution
```

### Phase → Task mapping

Each phase becomes one `grid.grid_tasks` row. Phases are ordered; phase N's task ID is added to phase N+1's `dependencies` array, so the DAG is enforced automatically.

### Phase data model

```typescript
{
  id: string          // local UUID (not the task UUID)
  title: string
  description: string
  steps: string[]     // numbered sub-steps for the agent
  tools: string[]     // expected tool calls or skills
  hardware_req: string
  notes: string       // private notes, not sent to agent
  checked: boolean    // include in queue?
  estimated_minutes?: number
}
```

---

## 12. Environment Variables

### Hub (`hub.py`, `db.py`)

| Variable | Default | Description |
|----------|---------|-------------|
| `DATABASE_URL` | `postgresql://daniel:choose_something_strong@localhost:5433/systemos` | Full asyncpg connection string |
| `POSTGRES_HOST` | `localhost` | Used if `DATABASE_URL` not set |
| `POSTGRES_PORT` | `5433` | |
| `POSTGRES_USER` | `daniel` | |
| `POSTGRES_PASSWORD` | — | |
| `POSTGRES_DB` | `systemos` | |
| `HERMES_HOME` | `~/.hermes` | Root directory for Hermes agent state (SOUL.md, skills, sessions) |
| `HERMES_GATEWAY_URL` | `http://localhost:8010` | Hermes agent gateway |
| `OLLAMA_URL` | `http://localhost:11434` | Ollama endpoint used by hub for plan/hermes endpoints |
| `NODE_OLLAMA_URL` | `http://localhost:11434` | Ollama endpoint announced to nodes on startup |

### Worker (`worker.py`, `capabilities.py`)

| Variable | Default | Description |
|----------|---------|-------------|
| `NODE_ID` | `mac_studio_64gb` | Unique identifier for this hardware node |
| `NODE_VRAM_GB` | — | VRAM available (GB). Used by `build_capabilities()` to determine which `hardware_req` tags this node serves |
| `NODE_OLLAMA_URL` | `http://localhost:11434` | Ollama endpoint on this specific node |
| `HUB_URL` | `http://localhost:8600` | Hub to register with and post logs to |
| `DATABASE_URL` | same as hub default | PostgreSQL — worker connects directly for atomic claiming |
| `HERMES_GATEWAY_URL` | `http://localhost:8010` | Hermes gateway; worker falls back to simulation if unreachable |

### Dispatcher (`dispatcher.py`)

| Variable | Default | Description |
|----------|---------|-------------|
| `GTQ_BURST_THRESHOLD` | `25` | Number of pending `gpu_diffusion` tasks before burst override fires |

---

## 13. Running the System

### Prerequisites

- PostgreSQL running at port 5433 (`docker start systemos-postgres`)
- Ollama running (local or via Tailscale to Mac)
- Node.js 18+ (for grid-ui dev)
- Python venv with `requirements.txt` installed

### 1. Apply database schema

```bash
psql -U daniel -h localhost -p 5433 -d systemos \
     -f /home/szmyt/server-services/systemOS/grid/schema.sql
```

This is idempotent — uses `CREATE TABLE IF NOT EXISTS` and `CREATE TYPE IF NOT EXISTS`.

### 2. Start the Hub

```bash
cd /home/szmyt/server-services

export DATABASE_URL="postgresql://daniel:<password>@localhost:5433/systemos"
export HERMES_HOME="$HOME/.hermes"
export HERMES_GATEWAY_URL="http://localhost:8010"
export OLLAMA_URL="http://100.76.139.41:11434"

uvicorn systemOS.grid.hub:app --host 0.0.0.0 --port 8600 --reload
```

Hub is now available at `http://localhost:8600`.

### 3. Start a Worker

Run one instance per physical node. Adjust `NODE_ID` and `NODE_VRAM_GB` per machine.

```bash
export NODE_ID="mac_studio_64gb"
export NODE_VRAM_GB="64"
export NODE_OLLAMA_URL="http://100.76.139.41:11434"
export HUB_URL="http://localhost:8600"
export DATABASE_URL="postgresql://daniel:<password>@localhost:5433/systemos"

python -m systemOS.grid.worker
```

The worker self-registers on startup and begins polling for tasks.

### 4. Start the UI

```bash
cd /home/szmyt/server-services/systemOS/grid-ui
npm install
npm run dev
```

Dashboard available at `http://localhost:5173`.

### 5. Submit a test task

```bash
curl -X POST http://localhost:8600/api/tasks/enqueue \
  -H "Content-Type: application/json" \
  -d '{
    "project_id": "test",
    "hardware_req": "llm_8b",
    "priority": 50,
    "payload": {
      "prompt": "Summarize the systemOS Grid in one sentence."
    }
  }'
```

Watch the task move PENDING → LOCKED → RUNNING → COMPLETED in the Tasks tab.
