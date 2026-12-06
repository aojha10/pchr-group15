from .choices import SEVERITIES
from .fields import f
from .options import PATIENT_OPTIONS

ALLERGIES = dict(
    table="allergy", title="Allergies", singular="Allergy", pk=["patient_id", "substance"],
    fields=[
        f("patient_id", "Patient", "fk", True, options=PATIENT_OPTIONS, key=True),
        f("substance", "Substance", required=True, key=True),
        f("reaction", "Reaction"),
        f("severity", "Severity", "select", True, choices=SEVERITIES),
        f("recorded_date", "Recorded on", "date", True, default="today"),
    ],
    list_sql="""SELECT a.patient_id, a.substance, p.first_name || ' ' || p.last_name AS patient,
                       a.reaction, a.severity, a.recorded_date
                FROM allergy a JOIN patient p ON p.patient_id = a.patient_id""",
    columns=[("patient", "Patient"), ("substance", "Substance"), ("reaction", "Reaction"),
             ("severity", "Severity"), ("recorded_date", "Recorded")],
    search=["p.first_name", "p.last_name", "a.substance"],
    filters=[dict(param="severity", label="Severity", sql="a.severity = %s", choices=[(x, x) for x in SEVERITIES])],
    order="p.last_name, a.substance",
)
