-- PCHR: Patient Controlled Health Record System
-- CSE 412 Phase 2, Group 15
-- 03_queries.sql : SELECT, INSERT, UPDATE and DELETE examples

SELECT e.encounter_id,
       e.encounter_date::date              AS visit_date,
       e.encounter_type,
       pr.first_name || ' ' || pr.last_name AS provider,
       pr.specialty,
       f.name                              AS facility,
       dc.icd_code,
       dc.description                      AS primary_diagnosis
FROM encounter e
JOIN provider pr ON pr.provider_id = e.provider_id
JOIN facility f  ON f.facility_id  = e.facility_id
LEFT JOIN encounter_diagnosis ed ON ed.encounter_id = e.encounter_id AND ed.is_primary
LEFT JOIN diagnosis_code dc      ON dc.icd_code     = ed.icd_code
WHERE e.patient_id = 1
ORDER BY e.encounter_date DESC;

SELECT p.patient_id,
       p.first_name || ' ' || p.last_name AS patient,
       ag.access_scope,
       ag.expires_on,
       COUNT(e.encounter_id)              AS visits_with_dr_kim,
       (SELECT COUNT(*)
          FROM lab_result lr
          JOIN encounter e2 ON e2.encounter_id = lr.encounter_id
         WHERE e2.patient_id = p.patient_id
           AND lr.flag <> 'Normal')       AS abnormal_labs
FROM access_grant ag
JOIN patient p        ON p.patient_id = ag.patient_id
LEFT JOIN encounter e ON e.patient_id = ag.patient_id
                     AND e.provider_id = ag.provider_id
WHERE ag.provider_id = 4
  AND CURRENT_DATE BETWEEN ag.granted_on AND ag.expires_on
  AND ag.revoked_on IS NULL
  AND p.is_active
GROUP BY p.patient_id, patient, ag.access_scope, ag.expires_on
ORDER BY abnormal_labs DESC, patient;

INSERT INTO encounter (patient_id, provider_id, facility_id, encounter_date,
                       encounter_type, reason_for_visit, notes)
SELECT 1, 1, 1, date_trunc('minute', LOCALTIMESTAMP), 'Telehealth',
       'Blood sugar follow-up',
       'Reviewed home glucose log, continue metformin'
WHERE EXISTS (SELECT 1
                FROM access_grant ag
               WHERE ag.patient_id = 1
                 AND ag.provider_id = 1
                 AND CURRENT_DATE BETWEEN ag.granted_on AND ag.expires_on
                 AND ag.revoked_on IS NULL)
RETURNING *;

UPDATE access_grant
SET revoked_on = CURRENT_DATE
WHERE patient_id = 1
  AND provider_id = 2
  AND revoked_on IS NULL
RETURNING *;

SELECT (SELECT COUNT(*) FROM encounter           WHERE encounter_id = 97) AS encounters,
       (SELECT COUNT(*) FROM encounter_diagnosis WHERE encounter_id = 97) AS diagnoses,
       (SELECT COUNT(*) FROM prescription        WHERE encounter_id = 97) AS prescriptions,
       (SELECT COUNT(*) FROM lab_result          WHERE encounter_id = 97) AS lab_results;

DELETE FROM encounter
WHERE patient_id = 1
  AND notes = 'Duplicate entry, created in error'
RETURNING encounter_id, patient_id, encounter_date, notes;

SELECT (SELECT COUNT(*) FROM encounter           WHERE encounter_id = 97) AS encounters,
       (SELECT COUNT(*) FROM encounter_diagnosis WHERE encounter_id = 97) AS diagnoses,
       (SELECT COUNT(*) FROM prescription        WHERE encounter_id = 97) AS prescriptions,
       (SELECT COUNT(*) FROM lab_result          WHERE encounter_id = 97) AS lab_results;

INSERT INTO encounter_diagnosis (encounter_id, icd_code, is_primary)
VALUES (93, 'E11.9', TRUE);
