from .fields import f

MEDICATIONS = dict(
    table="medication", title="Medications (RxNorm)", singular="Medication", pk=["medication_id"],
    reference=True,
    fields=[
        f("rxnorm_code", "RxNorm code", required=True),
        f("name", "Name", required=True),
        f("form", "Form"),
        f("strength", "Strength"),
    ],
    list_sql="SELECT medication_id, rxnorm_code, name, form, strength FROM medication",
    columns=[("medication_id", "ID"), ("rxnorm_code", "RxNorm"), ("name", "Name"), ("form", "Form"),
             ("strength", "Strength")],
    search=["name", "rxnorm_code"],
    filters=[],
    order="name",
)
