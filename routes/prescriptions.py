import psycopg2
from flask import flash, redirect, render_template, request, url_for

from db import friendly_error
from helpers.allergies import allergy_conflicts
from helpers.forms import default_values, field_options, form_values
from helpers.records import insert_row
from routes.registry import route
from tables import TABLES

@route("/prescriptions/new", methods=["GET", "POST"])
def prescription_new():
    cfg = TABLES["prescriptions"]
    values = default_values(cfg)
    warnings = []
    if request.method == "POST":
        values = request.form.to_dict()
        try:
            data = form_values(cfg)
            warnings = allergy_conflicts(data["encounter_id"], data["medication_id"])
            if warnings and "override" not in request.form:
                flash("Allergy warning: review the conflict below, then tick the box to prescribe anyway.", "warning")
            else:
                insert_row(cfg, data)
                flash("Prescription added.", "success")
                return redirect(url_for("encounter_detail", eid=data["encounter_id"]))
        except ValueError as exc:
            flash(str(exc), "danger")
        except psycopg2.Error as exc:
            flash(friendly_error(exc), "danger")
    return render_template("form.html", cfg=cfg, key="prescriptions", values=values, editing=False,
                           warnings=warnings, action=url_for("prescription_new"),
                           opts={f["name"]: field_options(f) for f in cfg["fields"]})
