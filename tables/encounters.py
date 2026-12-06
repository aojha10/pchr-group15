from .choices import ENCOUNTER_TYPES
from .fields import f
from .options import PATIENT_OPTIONS, PROVIDER_OPTIONS, FACILITY_OPTIONS

ENCOUNTERS = dict(
    table="encounter", title="Visits (Encounters)", singular="Visit", pk=["encounter_id"],
    detail="encounter_detail", detail_arg="eid", custom_create="encounter_new",
    fields=[
        f("patient_id", "Patient", "fk", True, options=PATIENT_OPTIONS),
        f("provider_id", "Provider", "fk", True, options=PROVIDER_OPTIONS),
        f("facility_id", "Facility", "fk", True, options=FACILITY_OPTIONS),
        f("encounter_date", "Date and time", "datetime", True),
        f("encounter_type", "Visit type", "select", True, choices=ENCOUNTER_TYPES),
        f("reason_for_visit", "Reason for visit", "textarea"),
        f("notes", "Notes", "textarea"),
    ],
    list_sql="""SELECT e.encounter_id, to_char(e.encounter_date, 'YYYY-MM-DD HH24:MI') AS visit_time,
                       e.encounter_type, p.first_name || ' ' || p.last_name AS patient,
                       'Dr. ' || pr.last_name AS provider, f.name AS facility,
                       (SELECT dc.icd_code || ' ' || dc.description FROM encounter_diagnosis ed
                          JOIN diagnosis_code dc ON dc.icd_code = ed.icd_code
                         WHERE ed.encounter_id = e.encounter_id AND ed.is_primary) AS primary_diagnosis
                FROM encounter e
                JOIN patient p   ON p.patient_id = e.patient_id
                JOIN provider pr ON pr.provider_id = e.provider_id
                JOIN facility f  ON f.facility_id = e.facility_id""",
    columns=[("encounter_id", "ID"), ("visit_time", "Date"), ("encounter_type", "Type"),
             ("patient", "Patient"), ("provider", "Provider"), ("facility", "Facility"),
             ("primary_diagnosis", "Primary diagnosis")],
    search=["p.first_name", "p.last_name", "e.reason_for_visit", "e.notes"],
    filters=[
        dict(param="type", label="Type", sql="e.encounter_type = %s", choices=[(t, t) for t in ENCOUNTER_TYPES]),
        dict(param="provider", label="Provider", sql="e.provider_id = %s", choices_sql=PROVIDER_OPTIONS),
        dict(param="from", label="From", sql="e.encounter_date >= %s", type="date"),
        dict(param="to", label="To", sql="e.encounter_date < %s::date + 1", type="date"),
    ],
    order="e.encounter_date DESC",
)
