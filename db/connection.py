import os

import psycopg2
import psycopg2.extras
from flask import g

DSN = os.environ.get("DATABASE_URL", "dbname=pchr")

def get_db():
    if "db" not in g:
        g.db = psycopg2.connect(DSN, cursor_factory=psycopg2.extras.RealDictCursor)
    return g.db

def close_db(_exc=None):
    db = g.pop("db", None)
    if db is not None:
        db.close()

def query(sql, params=None, one=False):
    with get_db().cursor() as cur:
        cur.execute(sql, params or ())
        rows = cur.fetchall()
    return (rows[0] if rows else None) if one else rows

def execute(sql, params=None, returning=False):
    db = get_db()
    try:
        with db.cursor() as cur:
            cur.execute(sql, params or ())
            result = cur.fetchall() if returning else cur.rowcount
        db.commit()
        return result
    except Exception:
        db.rollback()
        raise
