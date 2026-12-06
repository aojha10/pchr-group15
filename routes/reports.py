from flask import render_template

from db import query
from routes.registry import route

@route("/reports")
def reports():
    by_provider = query("""
        SELECT 'Dr. ' || pr.first_name || ' ' || pr.last_name AS provider, pr.specialty,
               COUNT(e.encounter_id) AS visits, COUNT(DISTINCT e.patient_id) AS patients,
               MAX(e.encounter_date)::date AS last_visit
        FROM provider pr LEFT JOIN encounter e ON e.provider_id = pr.provider_id
        GROUP BY pr.provider_id ORDER BY visits DESC, provider""")
    top_dx = query("""
        SELECT dc.icd_code, dc.description, COUNT(*) AS times_recorded,
               COUNT(DISTINCT e.patient_id) AS patients
        FROM encounter_diagnosis ed
        JOIN diagnosis_code dc ON dc.icd_code = ed.icd_code
        JOIN encounter e ON e.encounter_id = ed.encounter_id
        WHERE dc.icd_code <> 'Z00.00'
        GROUP BY dc.icd_code, dc.description
        HAVING COUNT(*) >= 2
        ORDER BY times_recorded DESC LIMIT 10""")
    top_meds = query("""
        SELECT m.name, m.strength, COUNT(*) AS prescriptions,
               SUM(CASE WHEN rx.end_date IS NULL OR rx.end_date >= CURRENT_DATE THEN 1 ELSE 0 END) AS current
        FROM prescription rx JOIN medication m ON m.medication_id = rx.medication_id
        GROUP BY m.medication_id ORDER BY prescriptions DESC LIMIT 10""")
    by_month = query("""
        SELECT to_char(date_trunc('month', encounter_date), 'YYYY-MM') AS month,
               COUNT(*) AS visits,
               SUM(CASE WHEN encounter_type = 'Urgent' THEN 1 ELSE 0 END) AS urgent
        FROM encounter GROUP BY 1 ORDER BY 1""")
    return render_template("reports.html", by_provider=by_provider, top_dx=top_dx, top_meds=top_meds,
                           by_month=by_month)
