"""SQLite connection helpers for the project."""

import os
import sqlite3
from pathlib import Path

import pandas as pd
import sqlalchemy

PROJECT_ROOT = Path(__file__).resolve().parent.parent
SQL_DIR = PROJECT_ROOT / "sql"
DB_PATH = Path(os.getenv("DB_PATH", PROJECT_ROOT / "data" / "database.db"))


def get_engine(db_path: Path = DB_PATH) -> sqlalchemy.Engine:
    """Return a SQLAlchemy engine for the SQLite database."""
    return sqlalchemy.create_engine(f"sqlite:///{db_path}")


def read_query(name: str) -> str:
    """Read a query from the sql/ folder, e.g. read_query("features.sql")."""
    return (SQL_DIR / name).read_text(encoding="utf-8")


def run_query(query: str, db_path: Path = DB_PATH, **params) -> pd.DataFrame:
    """Run a query and return the result as a DataFrame."""
    with get_engine(db_path).connect() as conn:
        return pd.read_sql(sqlalchemy.text(query), conn, params=params)


if __name__ == "__main__":
    print(f"SQLite version: {sqlite3.sqlite_version}")
    if not DB_PATH.exists():
        print(f"Database not found at {DB_PATH}. See README for setup.")
    else:
        tables = run_query("SELECT name FROM sqlite_master WHERE type = 'table'")
        print(f"Database: {DB_PATH}")
        print(f"Tables: {', '.join(tables['name']) or '(none)'}")
