-- PCHR: Patient Controlled Health Record System
-- CSE 412 Phase 2, Group 15
-- 01_schema.sql : DDL for all tables in the Phase 1 ER diagram

DROP TABLE IF EXISTS lab_result, prescription, encounter_diagnosis, allergy,
    access_grant, encounter, medication, diagnosis_code, facility,
    provider, patient CASCADE;

CREATE TABLE patient (
    patient_id     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name     VARCHAR(50)  NOT NULL,
    last_name      VARCHAR(50)  NOT NULL,
    date_of_birth  DATE         NOT NULL,
    sex            VARCHAR(10)  NOT NULL CHECK (sex IN ('Female', 'Male', 'Other')),
    email          VARCHAR(100) NOT NULL UNIQUE,
    phone          VARCHAR(20),
    password_hash  VARCHAR(255) NOT NULL,
    is_active      BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE TABLE provider (
    provider_id     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name      VARCHAR(50)  NOT NULL,
    last_name       VARCHAR(50)  NOT NULL,
    specialty       VARCHAR(60)  NOT NULL,
    license_number  VARCHAR(20)  NOT NULL UNIQUE,
    email           VARCHAR(100) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL
);

CREATE TABLE facility (
    facility_id    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name           VARCHAR(100) NOT NULL,
    facility_type  VARCHAR(10)  NOT NULL CHECK (facility_type IN ('Clinic', 'Hospital', 'Lab')),
    address        VARCHAR(150),
    city           VARCHAR(60)  NOT NULL,
    state          CHAR(2)      NOT NULL,
    phone          VARCHAR(20)
);

CREATE TABLE encounter (
    encounter_id      INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id        INT NOT NULL REFERENCES patient (patient_id) ON DELETE CASCADE,
    provider_id       INT NOT NULL REFERENCES provider (provider_id) ON DELETE RESTRICT,
    facility_id       INT NOT NULL REFERENCES facility (facility_id) ON DELETE RESTRICT,
    encounter_date    TIMESTAMP   NOT NULL,
    encounter_type    VARCHAR(12) NOT NULL
        CHECK (encounter_type IN ('Checkup', 'Follow-up', 'Urgent', 'Telehealth')),
    reason_for_visit  TEXT,
    notes             TEXT
);

CREATE TABLE access_grant (
    grant_id      INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id    INT NOT NULL REFERENCES patient (patient_id) ON DELETE CASCADE,
    provider_id   INT NOT NULL REFERENCES provider (provider_id) ON DELETE CASCADE,
    access_scope  VARCHAR(12) NOT NULL
        CHECK (access_scope IN ('Full', 'Visits', 'Medications', 'Labs')),
    granted_on    DATE NOT NULL,
    expires_on    DATE NOT NULL,
    revoked_on    DATE,
    CHECK (expires_on > granted_on),
    CHECK (revoked_on IS NULL OR revoked_on >= granted_on)
);

CREATE TABLE diagnosis_code (
    icd_code     VARCHAR(10)  PRIMARY KEY,
    description  VARCHAR(200) NOT NULL,
    category     VARCHAR(60)
);

CREATE TABLE encounter_diagnosis (
    encounter_id  INT         NOT NULL REFERENCES encounter (encounter_id) ON DELETE CASCADE,
    icd_code      VARCHAR(10) NOT NULL REFERENCES diagnosis_code (icd_code) ON DELETE RESTRICT,
    is_primary    BOOLEAN     NOT NULL DEFAULT FALSE,
    PRIMARY KEY (encounter_id, icd_code)
);

CREATE UNIQUE INDEX one_primary_dx_per_encounter
    ON encounter_diagnosis (encounter_id) WHERE is_primary;

CREATE TABLE medication (
    medication_id  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    rxnorm_code    VARCHAR(10)  NOT NULL UNIQUE,
    name           VARCHAR(100) NOT NULL,
    form           VARCHAR(30),
    strength       VARCHAR(30)
);

CREATE TABLE prescription (
    prescription_id    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    encounter_id       INT NOT NULL REFERENCES encounter (encounter_id) ON DELETE CASCADE,
    medication_id      INT NOT NULL REFERENCES medication (medication_id) ON DELETE RESTRICT,
    dosage             VARCHAR(50) NOT NULL,
    frequency          VARCHAR(50) NOT NULL,
    start_date         DATE NOT NULL,
    end_date           DATE,
    refills_remaining  INT  NOT NULL DEFAULT 0 CHECK (refills_remaining >= 0),
    CHECK (end_date IS NULL OR end_date >= start_date)
);

CREATE TABLE lab_result (
    lab_result_id    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    encounter_id     INT NOT NULL REFERENCES encounter (encounter_id) ON DELETE CASCADE,
    test_name        VARCHAR(100) NOT NULL,
    result_value     VARCHAR(30)  NOT NULL,
    unit             VARCHAR(20),
    reference_range  VARCHAR(30),
    flag             VARCHAR(10)  NOT NULL CHECK (flag IN ('Normal', 'High', 'Low', 'Critical')),
    result_date      DATE         NOT NULL
);

CREATE TABLE allergy (
    patient_id     INT          NOT NULL REFERENCES patient (patient_id) ON DELETE CASCADE,
    substance      VARCHAR(100) NOT NULL,
    reaction       VARCHAR(100),
    severity       VARCHAR(10)  NOT NULL CHECK (severity IN ('Mild', 'Moderate', 'Severe')),
    recorded_date  DATE         NOT NULL,
    PRIMARY KEY (patient_id, substance)
);
