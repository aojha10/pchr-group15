import datetime as dt

import psycopg2
from flask import abort, flash, redirect, render_template, request, url_for

from db import execute, friendly_error, query
from helpers.records import options
from routes.registry import route
from tables import ENCOUNTER_TYPES, FACILITY_OPTIONS, GRANT_STATUS_SQL, PATIENT_OPTIONS, PROVIDER_OPTIONS

@route("/visits/new", methods=["GET", "POST"])
def encounter_new():
    values = {"encounter_date": dt.datetime.now().strftime("%Y-%m-%dT%H:%M"), **request.args.to_dict()}
    if request.method == "POST":
        values = request.form.to_dict()
        dx_codes = request.form.getlist("dx")
        primary = request.form.get("primary_dx") or (dx_codes[0] if dx_codes else None)
        try:
            for name in ("patient_id", "provider_id", "facility_id", "encounter_date", "encounter_type"):
                if not values.get(name):
                    raise ValueError("Patient, provider, facility, date and type are required.")
            rows = execute(f"""
                INSERT INTO encounter (patient_id, provider_id, facility_id, encounter_date,
                                       encounter_type, reason_for_visit, notes)
                SELECT %s, %s, %s, %s, %s, %s, %s
                WHERE EXISTS (SELECT 1 FROM access_grant ag
                              WHERE ag.patient_id = %s AND ag.provider_id = %s
                                AND {GRANT_STATUS_SQL} = 'Active'
                                AND ag.access_scope IN ('Full', 'Visits'))
                RETURNING encounter_id""",
                [values["patient_id"], values["provider_id"], values["facility_id"], values["encounter_date"],
                 values["encounter_type"], values.get("reason_for_visit") or None, values.get("notes") or None,
                 values["patient_id"], values["provider_id"]], returning=True)
            if not rows:
                raise ValueError("Access denied: this patient has no active Full or Visits grant for this provider, "
                                 "so the visit was not saved.")
            eid = rows[0]["encounter_id"]
            for code in dx_codes:
                execute("INSERT INTO encounter_diagnosis (encounter_id, icd_code, is_primary) VALUES (%s, %s, %s)",
                        [eid, code, code == primary])
            flash(f"Visit #{eid} recorded.", "success")
            return redirect(url_for("encounter_detail", eid=eid))
        except ValueError as exc:
            flash(str(exc), "danger")
        except psycopg2.Error as exc:
            flash(friendly_error(exc), "danger")
    return render_template("visit_form.html", values=values, dx_selected=request.form.getlist("dx"),
                           patients=options(PATIENT_OPTIONS), providers=options(PROVIDER_OPTIONS),
                           facilities=options(FACILITY_OPTIONS), types=ENCOUNTER_TYPES,
                           codes=query("SELECT icd_code, description FROM diagnosis_code ORDER BY icd_code"))

@route("/visits/<int:eid>")
def encounter_detail(eid):
    v = query("""
        SELECT e.*, p.first_name || ' ' || p.last_name AS patient,
               'Dr. ' || pr.first_name || ' ' || pr.last_name AS provider, pr.specialty, f.name AS facility
        FROM encounter e
        JOIN patient p   ON p.patient_id = e.patient_id
        JOIN provider pr ON pr.provider_id = e.provider_id
        JOIN facility f  ON f.facility_id = e.facility_id
        WHERE e.encounter_id = %s""", [eid], one=True)
    if v is None:
        abort(404)
    dx = query("""SELECT ed.*, dc.description FROM encounter_diagnosis ed
                  JOIN diagnosis_code dc ON dc.icd_code = ed.icd_code
                  WHERE ed.encounter_id = %s ORDER BY ed.is_primary DESC, ed.icd_code""", [eid])
    rx = query("""SELECT rx.*, m.name, m.strength, m.rxnorm_code FROM prescription rx
                  JOIN medication m ON m.medication_id = rx.medication_id
                  WHERE rx.encounter_id = %s ORDER BY rx.prescription_id""", [eid])
    labs = query("SELECT * FROM lab_result WHERE encounter_id = %s ORDER BY lab_result_id", [eid])
    codes = query("""SELECT icd_code, description FROM diagnosis_code
                     WHERE icd_code NOT IN (SELECT icd_code FROM encounter_diagnosis WHERE encounter_id = %s)
                     ORDER BY icd_code""", [eid])
    return render_template("visit.html", v=v, dx=dx, rx=rx, labs=labs, codes=codes)

@route("/visits/<int:eid>/delete", methods=["POST"])
def encounter_delete(eid):
    counts = query("""SELECT (SELECT COUNT(*) FROM encounter_diagnosis WHERE encounter_id = %s) AS dx,
                             (SELECT COUNT(*) FROM prescription WHERE encounter_id = %s) AS rx,
                             (SELECT COUNT(*) FROM lab_result WHERE encounter_id = %s) AS labs,
                             (SELECT patient_id FROM encounter WHERE encounter_id = %s) AS patient_id""",
                   [eid] * 4, one=True)
    execute("DELETE FROM encounter WHERE encounter_id = %s", [eid])
    flash(f"Visit #{eid} deleted. ON DELETE CASCADE also removed {counts['dx']} diagnoses, "
          f"{counts['rx']} prescriptions and {counts['labs']} lab results.", "success")
    if counts["patient_id"]:
        return redirect(url_for("patient_detail", pid=counts["patient_id"]))
    return redirect(url_for("table_list", key="encounters"))
