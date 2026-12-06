from .choices import FLAGS
from .fields import f
from .options import ENCOUNTER_OPTIONS

LABS = dict(
    table="lab_result", title="Lab Results", singular="Lab Result", pk=["lab_result_id"],
    fields=[
        f("encounter_id", "Visit", "fk", True, options=ENCOUNTER_OPTIONS),
        f("test_name", "Test name", required=True),
        f("result_value", "Result", required=True),
        f("unit", "Unit"),
        f("reference_range", "Reference range"),
        f("flag", "Flag", "select", True, choices=FLAGS),
        f("result_date", "Result date", "date", True, default="today"),
    ],
    list_sql="""SELECT lr.lab_result_id, p.first_name || ' ' || p.last_name AS patient, lr.test_name,
                       lr.result_value, lr.unit, lr.reference_range, lr.flag, lr.result_date, lr.encounter_id
                FROM lab_result lr
                JOIN encounter e ON e.encounter_id = lr.encounter_id
                JOIN patient p   ON p.patient_id = e.patient_id""",
    columns=[("lab_result_id", "ID"), ("patient", "Patient"), ("test_name", "Test"),
             ("result_value", "Result"), ("unit", "Unit"), ("reference_range", "Range"),
             ("flag", "Flag"), ("result_date", "Date"), ("encounter_id", "Visit")],
    search=["p.first_name", "p.last_name", "lr.test_name"],
    filters=[dict(param="flag", label="Flag", sql="lr.flag = %s", choices=[(x, x) for x in FLAGS])],
    order="lr.result_date DESC, lr.lab_result_id DESC",
)
