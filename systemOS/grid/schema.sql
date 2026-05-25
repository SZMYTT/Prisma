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
