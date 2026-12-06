from .choices import FACILITY_TYPES
from .fields import f

FACILITIES = dict(
    table="facility", title="Facilities", singular="Facility", pk=["facility_id"], reference=True,
    fields=[
        f("name", "Name", required=True),
        f("facility_type", "Type", "select", True, choices=FACILITY_TYPES),
        f("address", "Address"),
        f("city", "City", required=True),
        f("state", "State (2 letters)", required=True, maxlength=2),
        f("phone", "Phone"),
    ],
    list_sql="SELECT facility_id, name, facility_type, address, city, state, phone FROM facility",
    columns=[("facility_id", "ID"), ("name", "Name"), ("facility_type", "Type"), ("address", "Address"),
             ("city", "City"), ("state", "State"), ("phone", "Phone")],
    search=["name", "city", "address"],
    filters=[dict(param="type", label="Type", sql="facility_type = %s", choices=[(x, x) for x in FACILITY_TYPES])],
    order="facility_id",
)
