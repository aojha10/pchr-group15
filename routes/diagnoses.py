import psycopg2
from flask import flash, redirect, request, url_for

from db import execute, friendly_error
from routes.registry import route

@route("/visits/<int:eid>/diagnoses", methods=["POST"])
def encounter_add_dx(eid):
    code = request.form.get("icd_code")
    primary = "is_primary" in request.form
    try:
        if primary:
            execute("UPDATE encounter_diagnosis SET is_primary = FALSE WHERE encounter_id = %s", [eid])
        execute("INSERT INTO encounter_diagnosis (encounter_id, icd_code, is_primary) VALUES (%s, %s, %s)",
                [eid, code, primary])
        flash(f"Diagnosis {code} added.", "success")
    except psycopg2.Error as exc:
        flash(friendly_error(exc), "danger")
    return redirect(url_for("encounter_detail", eid=eid))

@route("/visits/<int:eid>/diagnoses/<code>/primary", methods=["POST"])
def encounter_primary_dx(eid, code):
    execute("UPDATE encounter_diagnosis SET is_primary = FALSE WHERE encounter_id = %s", [eid])
    execute("UPDATE encounter_diagnosis SET is_primary = TRUE WHERE encounter_id = %s AND icd_code = %s", [eid, code])
    flash(f"{code} is now the primary diagnosis.", "success")
    return redirect(url_for("encounter_detail", eid=eid))

@route("/visits/<int:eid>/diagnoses/<code>/delete", methods=["POST"])
def encounter_delete_dx(eid, code):
    execute("DELETE FROM encounter_diagnosis WHERE encounter_id = %s AND icd_code = %s", [eid, code])
    flash(f"Diagnosis {code} removed.", "success")
    return redirect(url_for("encounter_detail", eid=eid))
