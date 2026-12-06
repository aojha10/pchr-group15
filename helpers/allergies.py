from db import query

def allergy_conflicts(encounter_id, medication_id):
    return query("""
        SELECT a.substance, a.reaction, a.severity, m.name AS medication
        FROM encounter e
        JOIN allergy a    ON a.patient_id = e.patient_id
        JOIN medication m ON m.medication_id = %s
        WHERE e.encounter_id = %s
          AND (m.name ILIKE '%%' || a.substance || '%%'
               OR a.substance ILIKE '%%' || m.name || '%%'
               OR (a.substance ILIKE 'penicillin%%' AND m.name ILIKE ANY (ARRAY['amoxicillin%%', 'ampicillin%%']))
               OR (a.substance ILIKE 'aspirin%%' AND m.name ILIKE ANY (ARRAY['ibuprofen%%', 'naproxen%%'])))""",
                 [medication_id, encounter_id])
