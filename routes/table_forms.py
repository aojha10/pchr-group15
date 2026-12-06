import psycopg2
from flask import abort, flash, redirect, render_template, request, url_for

from db import execute, friendly_error, query
from helpers.forms import default_values, display_value, field_options, form_values
from helpers.records import get_cfg, insert_row, pk_from_request, pk_where
from routes.registry import route

@route("/t/<key>/new", methods=["GET", "POST"])
def table_new(key):
    cfg = get_cfg(key)
    if cfg.get("custom_create"):
        return redirect(url_for(cfg["custom_create"], **request.args))
    values = default_values(cfg)
    if request.method == "POST":
        values = request.form.to_dict()
        try:
            data = form_values(cfg)
            insert_row(cfg, data)
            flash(f"{cfg['singular']} added.", "success")
            return redirect(url_for("table_list", key=key))
        except ValueError as exc:
            flash(str(exc), "danger")
        except psycopg2.Error as exc:
            flash(friendly_error(exc), "danger")
    return render_template("form.html", cfg=cfg, key=key, values=values, editing=False,
                           opts={f["name"]: field_options(f) for f in cfg["fields"]})

@route("/t/<key>/edit", methods=["GET", "POST"])
def table_edit(key):
    cfg = get_cfg(key)
    pk = pk_from_request(cfg)
    row = query(f"SELECT * FROM {cfg['table']} WHERE {pk_where(cfg)}", pk, one=True)
    if row is None:
        abort(404)
    values = {f["name"]: display_value(f, row.get(f["name"])) for f in cfg["fields"]}
    if request.method == "POST":
        values.update(request.form.to_dict())
        try:
            data = form_values(cfg, editing=True)
            sets = ", ".join(f"{c} = %s" for c in data)
            execute(f"UPDATE {cfg['table']} SET {sets} WHERE {pk_where(cfg)}", list(data.values()) + pk)
            flash(f"{cfg['singular']} updated.", "success")
            nxt = request.form.get("next")
            return redirect(nxt or url_for("table_list", key=key))
        except ValueError as exc:
            flash(str(exc), "danger")
        except psycopg2.Error as exc:
            flash(friendly_error(exc), "danger")
    return render_template("form.html", cfg=cfg, key=key, values=values, editing=True,
                           pk=dict(zip(cfg["pk"], pk)), next=request.args.get("next", ""),
                           opts={f["name"]: field_options(f) for f in cfg["fields"]})

@route("/t/<key>/delete", methods=["POST"])
def table_delete(key):
    cfg = get_cfg(key)
    pk = pk_from_request(cfg)
    try:
        n = execute(f"DELETE FROM {cfg['table']} WHERE {pk_where(cfg)}", pk)
        flash(f"{cfg['singular']} deleted." if n else "Nothing was deleted.", "success" if n else "warning")
    except psycopg2.Error as exc:
        flash(friendly_error(exc), "danger")
    return redirect(request.form.get("next") or url_for("table_list", key=key))
