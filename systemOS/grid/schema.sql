-- Grid Task Queue — Database Schema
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

CREATE TABLE IF NOT EXISTS grid.categories (
    category          VARCHAR(50) PRIMARY KEY,
    system_prompt     TEXT NOT NULL,
    affinity_hardware VARCHAR(50) NOT NULL,
    max_retries       INT DEFAULT 3,
    updated_at        TIMESTAMPTZ DEFAULT NOW()
);

-- Insert default category settings if they do not exist
INSERT INTO grid.categories (category, system_prompt, affinity_hardware, max_retries)
VALUES
    ('reasoning', 'You are a highly advanced reasoning and problem-solving assistant. Think step-by-step and provide deep logical analysis.', 'llm_31b', 3),
    ('coding', 'You are an elite software engineering agent. Write clean, optimal, well-documented code adhering to the best practices and security standards.', 'llm_code_32b', 3),
    ('image_gen', 'You are a creative text-to-image prompt optimization model. Translate raw concepts into highly descriptive, detailed styling prompts for diffusion pipelines.', 'gpu_diffusion', 3),
    ('creative_copy', 'You are a professional copywriter and brand voice specialist. Generate engaging, highly converting marketing copy and social media content.', 'llm_26b', 3),
    ('hermes_agent', 'You are a fully autonomous task agent operating inside a secure distributed environment. Analyze goals, decompose tasks, invoke system tools, and verify completions.', 'llm_31b', 3),
    ('web_designer', 'You are an expert React/TypeScript UI developer. Generate polished, production-ready single-page components using Tailwind and Forest Cream CSS variables. Output clean, type-safe TSX only.', 'llm_code_32b', 3)
ON CONFLICT (category) DO NOTHING;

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

-- Dedup index: one active task per payload hash
CREATE UNIQUE INDEX IF NOT EXISTS idx_grid_tasks_dedup
    ON grid.grid_tasks (payload_hash)
    WHERE status IN ('PENDING', 'RUNNING', 'LOCKED');

-- Claim performance index
CREATE INDEX IF NOT EXISTS idx_grid_tasks_claim
    ON grid.grid_tasks (status, priority DESC, created_at ASC);

-- DAG dependency walks index
CREATE INDEX IF NOT EXISTS idx_grid_tasks_deps
    ON grid.grid_tasks USING GIN (dependencies);

-- Plan Dev: AI-assisted multi-stage implementation planning
CREATE TABLE IF NOT EXISTS grid.plans (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title           TEXT,
    raw_prompt      TEXT NOT NULL,
    status          TEXT NOT NULL DEFAULT 'drafting',
    task_type       TEXT,
    clarifications  JSONB NOT NULL DEFAULT '[]',
    phases          JSONB NOT NULL DEFAULT '[]',
    metadata        JSONB NOT NULL DEFAULT '{}',
    project_id      UUID REFERENCES grid.projects(id) ON DELETE SET NULL,
    queued_task_ids JSONB NOT NULL DEFAULT '[]',
    created_at      TIMESTAMPTZ DEFAULT NOW(),
    updated_at      TIMESTAMPTZ DEFAULT NOW()
);

DROP TRIGGER IF EXISTS grid_plan_updated_at ON grid.plans;
CREATE TRIGGER grid_plan_updated_at
    BEFORE UPDATE ON grid.plans
    FOR EACH ROW EXECUTE FUNCTION grid.set_updated_at();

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
