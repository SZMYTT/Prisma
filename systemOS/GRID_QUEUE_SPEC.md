# systemOS Grid Task Queue (GTQ) — Engineering Specification

This document defines the architecture, database schema, and operational specifications for the distributed, hardware-aware task queue within the `server-services` ecosystem.

---

## 1. System Architecture

The system utilizes an event-driven, hub-and-spoke distributed queue. A centralized **Hub** (PostgreSQL + FastAPI) manages state, while independent **Spoke Workers** running on local network machines register their hardware capabilities and consume tasks.

```
+-----------------------------------------------------------+
|                        CENTRAL HUB                        |
|                                                           |
|  +--------------------+       +-----------------------+   |
|  |                    |       |                       |   |
|  |  PostgreSQL DB     +======>+  FastAPI Controller   |   |
|  |  (Queue State)     |       |  (Task Orchestration) |   |
|  |                    |       |                       |   |
|  +---------+----------+       +-----------+-----------+   |
+------------|------------------------------|---------------+
             |                              |
             | LISTEN/NOTIFY                | HTTP POST /claim
             | (Instant Wakeup)             |
             v                              v
+------------+------------------------------+---------------+
|                       DISTRIBUTED SPOKE                   |
|                                                           |
|  +-----------------------------------------------------+  |
|  | Node Worker Daemon                                  |  |
|  | (Runs on Mac Studio, RTX GPU PC, or helper nodes)   |  |
|  +--------------------------+--------------------------+  |
|                             |                             |
|                             v                             |
|              +--------------+--------------+              |
|              | Local Model Engines         |              |
|              | (Ollama, llama.cpp, FLUX)   |              |
|              +-----------------------------+              |
+-----------------------------------------------------------+
```

---

## 2. Advanced System Features

### A. Event-Driven Wakeups (PostgreSQL `LISTEN / NOTIFY`)
To prevent database locks and unnecessary CPU overhead caused by high-frequency polling, GTQ uses native PostgreSQL pub/sub channels:
1. When a new task enters the `grid_tasks` table with a `PENDING` status, a database trigger automatically runs `NOTIFY task_channel, 'new_task';`.
2. Worker nodes hold an open, asynchronous listener connection. The moment a notification is broadcast, the worker wakes up instantly to claim the task.

### B. KV Cache Preemption & State Saving
To handle emergency VRAM overrides (e.g., pausing an active 31B coding model to process an urgent batch of image generations) without losing conversational context:
1. When a worker receives a `PREEMPT` signal, it issues a save-state command to the local LLM engine (e.g., `llama.cpp`'s session dump API).
2. The active KV cache state of the conversation is serialized and saved to a temporary local binary file (`.bin`).
3. The LLM is unloaded, VRAM is cleared, and the worker executes the high-priority batch (e.g., FLUX image generation).
4. Once completed, the LLM is reloaded, and the binary KV state is injected back. The agent resumes thinking **instantly**, skipping the expensive token-reprocessing phase.

### C. Standardized OpenAI-Compatible API Gateway
All workers communicate with local model backends using a standardized, OpenAI-compatible completion schema. This decouples worker logic from individual frameworks (Ollama, LM Studio, vLLM, or MLX) and permits seamless cloud-fallback scaling if local hardware is fully occupied.

### D. Dynamic Priority Aging
To eliminate "task starvation" (where low-priority jobs sit pending indefinitely due to a constant stream of higher-priority tasks), a background queue runner runs a periodic aging procedure:
```sql
UPDATE core.grid_tasks
SET priority = LEAST(priority + 1, 100)
WHERE status = 'PENDING'
  AND age(now(), created_at) > INTERVAL '12 hours';
```

---

## 3. Database Schema Specification

```sql
CREATE SCHEMA IF NOT EXISTS core;

CREATE TYPE task_status AS ENUM ('PENDING', 'LOCKED', 'RUNNING', 'FAILED', 'COMPLETED', 'BLOCKED');
CREATE TYPE node_status AS ENUM ('IDLE', 'BUSY', 'OFFLINE', 'PREEMPTED');

-- Projects Registry
CREATE TABLE core.projects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL UNIQUE,
    category VARCHAR(50) NOT NULL,
    is_paused BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Distributed Grid Tasks Queue
CREATE TABLE core.grid_tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    project_id UUID NOT NULL REFERENCES core.projects(id) ON DELETE CASCADE,
    status task_status DEFAULT 'PENDING',
    priority INT CHECK (priority >= 1 AND priority <= 100) DEFAULT 50,
    
    -- Dependency Graph (DAG) support
    dependencies UUID[] DEFAULT '{}',
    
    -- Hardware and Execution Parameters
    hardware_req VARCHAR(50) NOT NULL, -- e.g., 'llm_31b', 'gpu_diffusion', 'cpu_only'
    target_model VARCHAR(100),         -- e.g., 'gemma4:31b', 'flux-schnell'
    
    payload JSONB NOT NULL,            -- Prompts, input directories, pipeline details
    results JSONB,                    -- Outputs, file paths, visual tokens
    error_log TEXT,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Node Hardware Registry
CREATE TABLE core.nodes (
    id VARCHAR(100) PRIMARY KEY,       -- e.g., 'mac_studio_64gb', 'windows_rtx4090'
    capabilities JSONB NOT NULL,       -- Array of supported tags: ["llm_31b", "gpu_diffusion"]
    current_status node_status DEFAULT 'IDLE',
    last_ping TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Indexing for high-performance scheduling queries
CREATE INDEX idx_tasks_claim ON core.grid_tasks (status, priority DESC, created_at ASC);
CREATE INDEX idx_tasks_dependencies ON core.grid_tasks USING gin (dependencies);
```

---

## 4. Atomic Task Locking (Race Condition Prevention)

When a node wakes up from a `NOTIFY` event, it must secure the task atomically to prevent dual-execution by competing nodes:

```sql
WITH target_task AS (
    SELECT id FROM core.grid_tasks
    WHERE status = 'PENDING'
      AND hardware_req = ANY(:node_capabilities)
      -- Confirm all tasks listed in dependencies are COMPLETED
      AND NOT EXISTS (
          SELECT 1 FROM unnest(dependencies) AS dep_id
          WHERE EXISTS (
              SELECT 1 FROM core.grid_tasks 
              WHERE id = dep_id AND status != 'COMPLETED'
          )
      )
    ORDER BY priority DESC, created_at ASC
    LIMIT 1
    FOR UPDATE SKIP LOCKED
)
UPDATE core.grid_tasks
SET status = 'LOCKED', updated_at = CURRENT_TIMESTAMP
FROM target_task
WHERE core.grid_tasks.id = target_task.id
RETURNING core.grid_tasks.*;
```

---

## 5. Development Phases

1. **Phase 1 (Data Foundation):** Write and migrate core SQLAlchemy models, alembic configurations, and establish database schema in the shared PostgreSQL container.
2. **Phase 2 (FastAPI Hub & Pub/Sub):** Build the FastAPI server endpoints `/api/tasks/enqueue`, `/api/nodes/ping`, and implement the asynchronous PG `LISTEN/NOTIFY` loop.
3. **Phase 3 (Node Worker Daemon):** Write the autonomous Python daemon (`systemOS/grid/worker.py`) that boots on separate PCs, pings the hub, listens to the channel, atomically locks pending tasks, and executes mockup functions.
4. **Phase 4 (DAG & Execution Fusing):** Integrate the recursive dependency checker and connect the actual model loaders, prompt templates, and the KV Cache preemptive save-state logic.
