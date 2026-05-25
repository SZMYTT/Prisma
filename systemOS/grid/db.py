# systemOS/grid/db.py
import asyncpg
import os
from typing import AsyncGenerator
import logging

logger = logging.getLogger(__name__)

_pool: asyncpg.Pool | None = None

def get_database_url() -> str:
    """Gets the database connection string from environment overrides or POSTGRES_ vars."""
    url = os.getenv("DATABASE_URL")
    if url:
        return url
    
    user = os.getenv("POSTGRES_USER", "daniel")
    password = os.getenv("POSTGRES_PASSWORD", "choose_something_strong")
    db_name = os.getenv("POSTGRES_DB", "systemos")
    port = os.getenv("POSTGRES_PORT", "5433")
    host = os.getenv("POSTGRES_HOST", "localhost")
    return f"postgresql://{user}:{password}@{host}:{port}/{db_name}"

async def create_pool() -> asyncpg.Pool:
    global _pool
    dsn = get_database_url()
    # Mask password for secure logging
    masked_dsn = dsn
    if "@" in dsn:
        credentials, host_info = dsn.split("@", 1)
        if ":" in credentials:
            proto_user, _pwd = credentials.rsplit(":", 1)
            masked_dsn = f"{proto_user}:****@{host_info}"
            
    logger.info("Initializing asyncpg pool connecting to %s", masked_dsn)
    _pool = await asyncpg.create_pool(
        dsn=dsn,
        min_size=2,
        max_size=10,
    )
    return _pool

async def get_pool() -> asyncpg.Pool:
    global _pool
    if _pool is None:
        _pool = await create_pool()
    return _pool

async def get_db_conn() -> AsyncGenerator:
    pool = await get_pool()
    async with pool.acquire() as conn:
        yield conn
