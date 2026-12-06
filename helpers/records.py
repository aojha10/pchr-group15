from flask import abort, request

from db import execute, query
from tables import TABLES

def get_cfg(key):
    cfg = TABLES.get(key)
    if cfg is None:
        abort(404)
    return cfg

def options(sql):
    return [(r["value"], r["label"]) for r in query(sql)]

def pk_from_request(cfg):
    values = [request.values.get(k) for k in cfg["pk"]]
    if any(v in (None, "") for v in values):
        abort(400)
    return values

def pk_where(cfg):
    return " AND ".join(f"{k} = %s" for k in cfg["pk"])

def insert_row(cfg, data):
    cols = list(data)
    sql = (f"INSERT INTO {cfg['table']} ({', '.join(cols)}) VALUES ({', '.join(['%s'] * len(cols))}) "
           f"RETURNING {', '.join(cfg['pk'])}")
    return execute(sql, [data[c] for c in cols], returning=True)[0]
