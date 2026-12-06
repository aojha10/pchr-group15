from flask import abort, flash, redirect, render_template, request, url_for

from db import execute, query
from helpers.records import options
from routes.registry import route
from tables import ENCOUNTER_TYPES, GRANT_STATUS_SQL

@route("/patients/<int:pid>")
def patient_detail(pid):
    patient = query("SELECT * FROM patient WHERE patient_id = %s", [pid], one=True)
    if patient is None:
        abort(404)
    where, params = ["e.patient_id = %s"], [pid]
    flt = {k: request.args.get(k, "").strip() for k in ("provider", "type", "dx", "med", "from", "to")}
    if flt["provider"]:
        where.append("e.provider_id = %s"); params.append(flt["provider"])
    if flt["type"]:
        where.append("e.encounter_type = %s"); params.append(flt["type"])
    if flt["from"]:
        where.append("e.encounter_date >= %s"); params.append(flt["from"])
    if flt["to"]:
        where.append("e.encounter_date < %s::date + 1"); params.append(flt["to"])
    if flt["dx"]:
        where.append("""EXISTS (SELECT 1 FROM encounter_diagnosis x JOIN diagnosis_code d ON d.icd_code = x.icd_code
                                 WHERE x.encounter_id = e.encounter_id
                                   AND (d.icd_code ILIKE %s OR d.description ILIKE %s))""")
        params += [f"%{flt['dx']}%"] * 2
    if flt["med"]:
        where.append("""EXISTS (SELECT 1 FROM prescription x JOIN medication m ON m.medication_id = x.medication_id
                                 WHERE x.encounter_id = e.encounter_id AND m.name ILIKE %s)""")
        params.append(f"%{flt['med']}%")
    timeline = query(f"""
        SELECT e.encounter_id, e.encounter_date, e.encounter_type, e.reason_for_visit,
               'Dr. ' || pr.first_name || ' ' || pr.last_name AS provider, pr.specialty, f.name AS facility,
               (SELECT string_agg(d.icd_code || ' ' || d.description, '; ' ORDER BY x.is_primary DESC)
                  FROM encounter_diagnosis x JOIN diagnosis_code d ON d.icd_code = x.icd_code
                 WHERE x.encounter_id = e.encounter_id) AS diagnoses,
               (SELECT string_agg(m.name, ', ') FROM prescription x
                  JOIN medication m ON m.medication_id = x.medication_id
                 WHERE x.encounter_id = e.encounter_id) AS medications,
               (SELECT COUNT(*) FROM lab_result x WHERE x.encounter_id = e.encounter_id AND x.flag <> 'Normal') AS abnormal
        FROM encounter e
        JOIN provider pr ON pr.provider_id = e.provider_id
        JOIN facility f  ON f.facility_id = e.facility_id
        WHERE {' AND '.join(where)}
        ORDER BY e.encounter_date DESC""", params)
    allergies = query("SELECT * FROM allergy WHERE patient_id = %s ORDER BY severity DESC, substance", [pid])
    grants = query(f"""
        SELECT ag.*, 'Dr. ' || pr.first_name || ' ' || pr.last_name AS provider, pr.specialty,
               {GRANT_STATUS_SQL} AS status
        FROM access_grant ag JOIN provider pr ON pr.provider_id = ag.provider_id
        WHERE ag.patient_id = %s
        ORDER BY ({GRANT_STATUS_SQL} = 'Active') DESC, ag.granted_on DESC""", [pid])
    meds = query("""
        SELECT rx.*, m.name, m.strength, m.form
        FROM prescription rx
        JOIN medication m ON m.medication_id = rx.medication_id
        JOIN encounter e  ON e.encounter_id = rx.encounter_id
        WHERE e.patient_id = %s AND (rx.end_date IS NULL OR rx.end_date >= CURRENT_DATE)
        ORDER BY rx.start_date DESC""", [pid])
    providers = options(f"""SELECT DISTINCT pr.provider_id AS value, 'Dr. ' || pr.last_name AS label
                            FROM encounter e JOIN provider pr ON pr.provider_id = e.provider_id
                            WHERE e.patient_id = {int(pid)} ORDER BY 2""")
    return render_template("patient.html", p=patient, timeline=timeline, allergies=allergies, grants=grants,
                           meds=meds, flt=flt, providers=providers, types=ENCOUNTER_TYPES)

@route("/patients/<int:pid>/active", methods=["POST"])
def patient_set_active(pid):
    active = request.form.get("active") == "true"
    execute("UPDATE patient SET is_active = %s WHERE patient_id = %s", [active, pid])
    flash("Account reactivated." if active else "Account deactivated (the record is kept).", "success")
    return redirect(url_for("patient_detail", pid=pid))
