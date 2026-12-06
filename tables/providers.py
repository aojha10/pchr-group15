from .fields import f

PROVIDERS = dict(
    table="provider", title="Providers", singular="Provider", pk=["provider_id"],
    detail="provider_detail", detail_arg="prid",
    fields=[
        f("first_name", "First name", required=True),
        f("last_name", "Last name", required=True),
        f("specialty", "Specialty", required=True),
        f("license_number", "License number", required=True),
        f("email", "Email", "email", True),
        f("password", "Password", "password"),
    ],
    list_sql="""SELECT provider_id, 'Dr. ' || first_name || ' ' || last_name AS name, specialty,
                       license_number, email
                FROM provider""",
    columns=[("provider_id", "ID"), ("name", "Name"), ("specialty", "Specialty"),
             ("license_number", "License"), ("email", "Email")],
    search=["first_name", "last_name", "specialty", "license_number", "email"],
    filters=[dict(param="specialty", label="Specialty", sql="specialty = %s",
                  choices_sql="SELECT DISTINCT specialty AS value, specialty AS label FROM provider ORDER BY 1")],
    order="provider_id",
)
