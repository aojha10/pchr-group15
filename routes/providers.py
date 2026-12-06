from flask import abort, render_template

from db import query
from routes.registry import route
from tables import GRANT_STATUS_SQL, TABLES

@route("/providers/<int:prid>")
def provider_detail(prid):
    provider = query("SELECT * FROM provider WHERE provider_id = %s", [prid], one=True)
    if provider is None:
        abort(404)
    patients = query(f"""
        SELECT p.patient_id, p.first_name || ' ' || p.last_name AS patient, ag.grant_id, ag.access_scope,
               ag.expires_on, COUNT(e.encounter_id) AS visits,
               (SELECT COUNT(*) FROM lab_result lr JOIN encounter e2 ON e2.encounter_id = lr.encounter_id
                 WHERE e2.patient_id = p.patient_id AND lr.flag <> 'Normal') AS abnormal_labs,
               (SELECT string_agg(a.substance, ', ') FROM allergy a WHERE a.patient_id = p.patient_id) AS allergies
        FROM access_grant ag
        JOIN patient p ON p.patient_id = ag.patient_id
        LEFT JOIN encounter e ON e.patient_id = ag.patient_id AND e.provider_id = ag.provider_id
        WHERE ag.provider_id = %s AND {GRANT_STATUS_SQL} = 'Active' AND p.is_active
        GROUP BY p.patient_id, patient, ag.grant_id, ag.access_scope, ag.expires_on
        ORDER BY abnormal_labs DESC, patient""", [prid])
    visits = query(TABLES["encounters"]["list_sql"] + " WHERE e.provider_id = %s ORDER BY e.encounter_date DESC LIMIT 10",
                   [prid])
    return render_template("provider.html", pr=provider, patients=patients, visits=visits)
