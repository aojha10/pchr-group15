from .allergies import ALLERGIES
from .choices import ENCOUNTER_TYPES
from .diagnoses import DIAGNOSES
from .encounters import ENCOUNTERS
from .facilities import FACILITIES
from .grant_status import GRANT_STATUS_SQL
from .grants import GRANTS
from .labs import LABS
from .medications import MEDICATIONS
from .options import ENCOUNTER_OPTIONS, FACILITY_OPTIONS, MEDICATION_OPTIONS, PATIENT_OPTIONS, PROVIDER_OPTIONS
from .patients import PATIENTS
from .prescriptions import PRESCRIPTIONS
from .providers import PROVIDERS

TABLES = {
    "patients": PATIENTS,
    "providers": PROVIDERS,
    "encounters": ENCOUNTERS,
    "grants": GRANTS,
    "prescriptions": PRESCRIPTIONS,
    "labs": LABS,
    "allergies": ALLERGIES,
    "facilities": FACILITIES,
    "diagnoses": DIAGNOSES,
    "medications": MEDICATIONS,
}

NAV = [
    ("Records", ["patients", "providers", "encounters", "grants"]),
    ("Clinical", ["prescriptions", "labs", "allergies"]),
    ("Reference data", ["facilities", "diagnoses", "medications"]),
]
