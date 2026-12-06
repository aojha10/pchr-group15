from .fields import f
from .options import MEDICATION_OPTIONS, ENCOUNTER_OPTIONS

PRESCRIPTIONS = dict(
    table="prescription", title="Prescriptions", singular="Prescription", pk=["prescription_id"],
    custom_create="prescription_new",
    fields=[
        f("encounter_id", "Visit", "fk", True, options=ENCOUNTER_OPTIONS),
        f("medication_id", "Medication", "fk", True, options=MEDICATION_OPTIONS),
        f("dosage", "Dosage", required=True),
        f("frequency", "Frequency", required=True),
        f("start_date", "Start date", "date", True, default="today"),
        f("end_date", "End date", "date"),
        f("refills_remaining", "Refills remaining", "int", True, default=0),
    ],
    list_sql="""SELECT rx.prescription_id, p.first_name || ' ' || p.last_name AS patient,
                       m.name || ' ' || COALESCE(m.strength, '') AS medication, rx.dosage, rx.frequency,
                       rx.start_date, rx.end_date, rx.refills_remaining, rx.encounter_id
                FROM prescription rx
                JOIN medication m ON m.medication_id = rx.medication_id
                JOIN encounter e  ON e.encounter_id = rx.encounter_id
                JOIN patient p    ON p.patient_id = e.patient_id""",
    columns=[("prescription_id", "ID"), ("patient", "Patient"), ("medication", "Medication"),
             ("dosage", "Dosage"), ("frequency", "Frequency"), ("start_date", "Start"),
             ("end_date", "End"), ("refills_remaining", "Refills"), ("encounter_id", "Visit")],
    search=["p.first_name", "p.last_name", "m.name"],
    filters=[dict(param="current", label="Status", sql="(rx.end_date IS NULL OR rx.end_date >= CURRENT_DATE) = %s",
                  choices=[("true", "Current"), ("false", "Ended")])],
    order="rx.prescription_id DESC",
)
