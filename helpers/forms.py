import datetime as dt

from flask import request
from werkzeug.security import generate_password_hash

from helpers.records import options

def field_options(field):
    if field["type"] == "fk":
        return options(field["options"])
    if field["type"] == "select":
        return [(c, c) for c in field["choices"]]
    return []

def form_values(cfg, editing=False):
    data = {}
    for fld in cfg["fields"]:
        name, ftype = fld["name"], fld["type"]
        if editing and fld.get("key"):
            continue
        if ftype == "bool":
            data[name] = name in request.form
            continue
        raw = request.form.get(name, "").strip()
        if ftype == "password":
            if raw:
                data["password_hash"] = generate_password_hash(raw)
            elif not editing:
                raise ValueError("A password is required for a new account.")
            continue
        if raw == "":
            if fld["required"]:
                raise ValueError(f"{fld['label']} is required.")
            data[name] = None
        elif ftype == "int":
            data[name] = int(raw)
        else:
            data[name] = raw
    return data

def display_value(fld, value):
    if value is None:
        return ""
    if fld["type"] == "datetime" and isinstance(value, dt.datetime):
        return value.strftime("%Y-%m-%dT%H:%M")
    if isinstance(value, (dt.date, dt.datetime)):
        return value.isoformat()
    return value

def default_values(cfg):
    vals = {}
    for fld in cfg["fields"]:
        d = fld.get("default")
        if d == "today":
            d = dt.date.today().isoformat()
        if d is not None:
            vals[fld["name"]] = d
    for k, v in request.args.items():
        vals[k] = v
    return vals
