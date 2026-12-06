from .choices import SEX
from .fields import f

PATIENTS = dict(
    table="patient", title="Patients", singular="Patient", pk=["patient_id"],
    detail="patient_detail", detail_arg="pid",
    fields=[
        f("first_name", "First name", required=True),
        f("last_name", "Last name", required=True),
        f("date_of_birth", "Date of birth", "date", True),
        f("sex", "Sex", "select", True, choices=SEX),
        f("email", "Email", "email", True),
        f("phone", "Phone"),
        f("password", "Password", "password"),
        f("is_active", "Active account", "bool", default=True),
    ],
    list_sql="""SELECT patient_id, first_name || ' ' || last_name AS name, date_of_birth, sex,
                       email, phone, is_active
                FROM patient""",
    columns=[("patient_id", "ID"), ("name", "Name"), ("date_of_birth", "Date of birth"),
             ("sex", "Sex"), ("email", "Email"), ("phone", "Phone"), ("is_active", "Active")],
    search=["first_name", "last_name", "email", "phone"],
    filters=[dict(param="active", label="Account", sql="is_active = %s",
                  choices=[("true", "Active"), ("false", "Deactivated")])],
    order="patient_id",
)
