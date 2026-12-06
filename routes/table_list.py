import math

from flask import render_template, request

from db import query
from helpers.records import get_cfg, options
from routes.registry import route

PAGE_SIZE = 25

@route("/t/<key>")
def table_list(key):
    cfg = get_cfg(key)
    where, params = [], []
    q = request.args.get("q", "").strip()
    if q and cfg["search"]:
        where.append("(" + " OR ".join(f"{c}::text ILIKE %s" for c in cfg["search"]) + ")")
        params += [f"%{q}%"] * len(cfg["search"])
    active_filters = {}
    for flt in cfg["filters"]:
        val = request.args.get(flt["param"], "").strip()
        if val:
            where.append(flt["sql"])
            params.append(val)
            active_filters[flt["param"]] = val
    where_sql = (" WHERE " + " AND ".join(where)) if where else ""

    total = query(f"SELECT COUNT(*) AS n FROM ({cfg['list_sql']}{where_sql}) sub", params, one=True)["n"]
    page = max(1, request.args.get("page", 1, type=int))
    pages = max(1, math.ceil(total / PAGE_SIZE))
    rows = query(f"{cfg['list_sql']}{where_sql} ORDER BY {cfg['order']} LIMIT %s OFFSET %s",
                 params + [PAGE_SIZE, (page - 1) * PAGE_SIZE])

    filters = []
    for flt in cfg["filters"]:
        choices = flt.get("choices") or (options(flt["choices_sql"]) if flt.get("choices_sql") else None)
        filters.append(dict(flt, choices=choices))
    return render_template("list.html", key=key, cfg=cfg, rows=rows, total=total, page=page, pages=pages,
                           q=q, filters=filters, active=active_filters)
