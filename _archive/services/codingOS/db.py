import asyncio
import logging
import os
from contextlib import contextmanager
from functools import partial
from pathlib import Path

import psycopg2
import psycopg2.extras

logger = logging.getLogger(__name__)


@contextmanager
def get_conn():
    conn = psycopg2.connect(
        host=os.getenv("POSTGRES_HOST", "localhost"),
        port=int(os.getenv("POSTGRES_PORT", 5433)),
        dbname=os.getenv("POSTGRES_DB", "systemos"),
        user=os.getenv("POSTGRES_USER", "daniel"),
        password=os.getenv("POSTGRES_PASSWORD", ""),
    )
    try:
        yield conn
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


def init_schema():
    schema_path = Path(__file__).parent / "db" / "schema.sql"
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute(schema_path.read_text())
    logger.info("[DB] coding schema initialised")


# ── Chat history (sync — called via run_in_executor) ──────────

def _save_message(session_id: str, role: str, content: str, task_id: str | None = None):
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                INSERT INTO coding.chat_history (session_id, role, content, task_id)
                VALUES (%s, %s, %s, %s)
                """,
                (session_id, role, content, task_id),
            )


def _load_history(session_id: str, limit: int = 60) -> list[dict]:
    with get_conn() as conn:
        with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute(
                """
                SELECT role, content, task_id, created_at
                FROM coding.chat_history
                WHERE session_id = %s
                ORDER BY created_at ASC
                LIMIT %s
                """,
                (session_id, limit),
            )
            return [dict(r) for r in cur.fetchall()]


def _clear_history(session_id: str):
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute(
                "DELETE FROM coding.chat_history WHERE session_id = %s",
                (session_id,),
            )


# ── Async wrappers ─────────────────────────────────────────────

async def save_message(session_id: str, role: str, content: str, task_id: str | None = None):
    loop = asyncio.get_event_loop()
    await loop.run_in_executor(None, partial(_save_message, session_id, role, content, task_id))


async def load_history(session_id: str, limit: int = 60) -> list[dict]:
    loop = asyncio.get_event_loop()
    return await loop.run_in_executor(None, partial(_load_history, session_id, limit))


async def clear_history(session_id: str):
    loop = asyncio.get_event_loop()
    await loop.run_in_executor(None, partial(_clear_history, session_id))
