from .choices import SCOPES
from .fields import f
from .grant_status import GRANT_STATUS_SQL
from .options import PATIENT_OPTIONS, PROVIDER_OPTIONS

GRANTS = dict(
    table="access_grant", title="Access Grants", singular="Access Grant", pk=["grant_id"],
    custom_actions=True,
    fields=[
        f("patient_id", "Patient", "fk", True, options=PATIENT_OPTIONS),
        f("provider_id", "Provider", "fk", True, options=PROVIDER_OPTIONS),
        f("access_scope", "Scope", "select", True, choices=SCOPES),
        f("granted_on", "Granted on", "date", True, default="today"),
        f("expires_on", "Expires on", "date", True),
        f("revoked_on", "Revoked on", "date"),
    ],
    list_sql=f"""SELECT ag.grant_id, p.first_name || ' ' || p.last_name AS patient,
                        'Dr. ' || pr.first_name || ' ' || pr.last_name AS provider,
                        ag.access_scope, ag.granted_on, ag.expires_on, ag.revoked_on,
                        {GRANT_STATUS_SQL} AS status
                 FROM access_grant ag
                 JOIN patient p   ON p.patient_id = ag.patient_id
                 JOIN provider pr ON pr.provider_id = ag.provider_id""",
    columns=[("grant_id", "ID"), ("patient", "Patient"), ("provider", "Provider"),
             ("access_scope", "Scope"), ("granted_on", "Granted"), ("expires_on", "Expires"),
             ("revoked_on", "Revoked"), ("status", "Status")],
    search=["p.first_name", "p.last_name", "pr.first_name", "pr.last_name"],
    filters=[
        dict(param="status", label="Status", sql=GRANT_STATUS_SQL + " = %s",
             choices=[("Active", "Active"), ("Expired", "Expired"), ("Revoked", "Revoked")]),
        dict(param="provider", label="Provider", sql="ag.provider_id = %s", choices_sql=PROVIDER_OPTIONS),
    ],
    order="ag.grant_id DESC",
)
