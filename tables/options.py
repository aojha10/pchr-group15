PATIENT_OPTIONS = """
    SELECT patient_id AS value,
           last_name || ', ' || first_name || '  (#' || patient_id || ')' AS label
    FROM patient ORDER BY last_name, first_name"""

PROVIDER_OPTIONS = """
    SELECT provider_id AS value,
           'Dr. ' || first_name || ' ' || last_name || '  (' || specialty || ')' AS label
    FROM provider ORDER BY last_name"""

FACILITY_OPTIONS = """
    SELECT facility_id AS value, name || '  (' || city || ')' AS label
    FROM facility ORDER BY name"""

MEDICATION_OPTIONS = """
    SELECT medication_id AS value, name || ' ' || COALESCE(strength, '') || ' ' || COALESCE(form, '') AS label
    FROM medication ORDER BY name"""

ENCOUNTER_OPTIONS = """
    SELECT e.encounter_id AS value,
           '#' || e.encounter_id || '  ' || p.first_name || ' ' || p.last_name
               || '  ' || to_char(e.encounter_date, 'YYYY-MM-DD') || '  ' || e.encounter_type AS label
    FROM encounter e JOIN patient p ON p.patient_id = e.patient_id
    ORDER BY e.encounter_id DESC"""
