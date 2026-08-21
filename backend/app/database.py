from typing import Generator

import psycopg
from psycopg_pool import ConnectionPool

from app.config import DATABASE_URL

pool: ConnectionPool | None = None


def open_pool():
    global pool
    pool = ConnectionPool(conninfo=DATABASE_URL, min_size=2, max_size=10, open=True)


def close_pool():
    global pool
    if pool:
        pool.close()
        pool = None


def get_conn() -> Generator[psycopg.Connection, None, None]:
    """Request-scoped connection that commits on success, rolls back on error."""
    with pool.connection() as conn:
        conn.autocommit = False
        try:
            yield conn
            conn.commit()
        except Exception:
            conn.rollback()
            raise
