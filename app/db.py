import os
from contextlib import contextmanager
from typing import Any, Dict, Iterable, Optional

import pandas as pd
from sqlalchemy import create_engine, text
from sqlalchemy.engine import Engine
from dotenv import load_dotenv

load_dotenv()


def _build_db_url() -> str:
    host = os.getenv("MYSQL_HOST", "localhost")
    port = int(os.getenv("MYSQL_PORT", "3306"))
    user = os.getenv("MYSQL_USER", "root")
    password = os.getenv("MYSQL_PASSWORD", "example")
    database = os.getenv("MYSQL_DATABASE", "travel_planner")
    return f"mysql+pymysql://{user}:{password}@{host}:{port}/{database}?charset=utf8mb4"


def get_engine(echo: bool = False) -> Engine:
    return create_engine(_build_db_url(), pool_pre_ping=True, echo=echo, future=True)


@contextmanager
def db_connect(engine: Optional[Engine] = None):
    eng = engine or get_engine()
    with eng.connect() as conn:
        yield conn


def run_query_df(sql: str, params: Optional[Dict[str, Any]] = None, engine: Optional[Engine] = None) -> pd.DataFrame:
    eng = engine or get_engine()
    with eng.connect() as conn:
        df = pd.read_sql(text(sql), conn, params=params)
    return df


def execute(sql: str, params: Optional[Dict[str, Any]] = None, engine: Optional[Engine] = None) -> None:
    eng = engine or get_engine()
    with eng.begin() as conn:
        conn.execute(text(sql), params or {})


def execute_sql_file(path: str, engine: Optional[Engine] = None) -> None:
    eng = engine or get_engine()
    with open(path, "r", encoding="utf-8") as f:
        sql_text = f.read()
    with eng.begin() as conn:
        for statement in [s.strip() for s in sql_text.split(";\n") if s.strip()]:
            conn.execute(text(statement))
