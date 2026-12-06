from .fields import f

DIAGNOSES = dict(
    table="diagnosis_code", title="Diagnosis Codes (ICD-10-CM)", singular="Diagnosis Code",
    pk=["icd_code"], reference=True,
    fields=[
        f("icd_code", "ICD-10-CM code", required=True, key=True),
        f("description", "Description", required=True),
        f("category", "Category"),
    ],
    list_sql="SELECT icd_code, description, category FROM diagnosis_code",
    columns=[("icd_code", "Code"), ("description", "Description"), ("category", "Category")],
    search=["icd_code", "description"],
    filters=[dict(param="category", label="Category", sql="category = %s",
                  choices_sql="SELECT DISTINCT category AS value, category AS label FROM diagnosis_code ORDER BY 1")],
    order="icd_code",
)
