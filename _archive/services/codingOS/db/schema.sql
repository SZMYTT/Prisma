-- codingOS/db/schema.sql
-- Runs inside the shared systemos database under the coding.* schema.

CREATE SCHEMA IF NOT EXISTS coding;

CREATE TABLE IF NOT EXISTS coding.chat_history (
    id         SERIAL      PRIMARY KEY,
    session_id TEXT        NOT NULL DEFAULT 'default',
    role       TEXT        NOT NULL CHECK (role IN ('user', 'assistant')),
    content    TEXT        NOT NULL,
    task_id    TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_coding_chat_session
    ON coding.chat_history (session_id, created_at DESC);
