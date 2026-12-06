from flask import render_template

from db import query
from routes.registry import route
from tables import GRANT_STATUS_SQL, TABLES

@route("/")
def dashboard():
    counts = query("""
        SELECT (SELECT COUNT(*) FROM patient WHERE is_active)            AS active_patients,
               (SELECT COUNT(*) FROM provider)                           AS providers,
               (SELECT COUNT(*) FROM encounter)                          AS visits,
               (SELECT COUNT(*) FROM access_grant ag WHERE """ + GRANT_STATUS_SQL + """ = 'Active') AS active_grants,
               (SELECT COUNT(*) FROM prescription
                 WHERE end_date IS NULL OR end_date >= CURRENT_DATE)    AS current_rx,
               (SELECT COUNT(*) FROM lab_result WHERE flag <> 'Normal')  AS abnormal_labs""", one=True)
    recent = query(TABLES["encounters"]["list_sql"] + " ORDER BY e.encounter_date DESC LIMIT 8")
    critical = query("""
        SELECT lr.lab_result_id, lr.test_name, lr.result_value, lr.unit, lr.flag, lr.result_date,
               p.patient_id, p.first_name || ' ' || p.last_name AS patient, lr.encounter_id
        FROM lab_result lr
        JOIN encounter e ON e.encounter_id = lr.encounter_id
        JOIN patient p   ON p.patient_id = e.patient_id
        WHERE lr.flag IN ('Critical', 'High', 'Low')
        ORDER BY (lr.flag = 'Critical') DESC, lr.result_date DESC
        LIMIT 8""")
    expiring = query(f"""
        SELECT ag.grant_id, p.patient_id, p.first_name || ' ' || p.last_name AS patient,
               'Dr. ' || pr.last_name AS provider, ag.access_scope, ag.expires_on
        FROM access_grant ag
        JOIN patient p   ON p.patient_id = ag.patient_id
        JOIN provider pr ON pr.provider_id = ag.provider_id
        WHERE {GRANT_STATUS_SQL} = 'Active'
        ORDER BY ag.expires_on
        LIMIT 6""")
    return render_template("dashboard.html", counts=counts, recent=recent, critical=critical, expiring=expiring)
