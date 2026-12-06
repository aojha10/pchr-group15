--
-- PostgreSQL database dump
--

\restrict kNI4kTsvfnoENhzXrCSTURWJCtxGKBinGQBdt2VQEwu2XziXYfdbvqpfTqXuoxE

-- Dumped from database version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: access_grant; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.access_grant (
    grant_id integer NOT NULL,
    patient_id integer NOT NULL,
    provider_id integer NOT NULL,
    access_scope character varying(12) NOT NULL,
    granted_on date NOT NULL,
    expires_on date NOT NULL,
    revoked_on date,
    CONSTRAINT access_grant_access_scope_check CHECK (((access_scope)::text = ANY ((ARRAY['Full'::character varying, 'Visits'::character varying, 'Medications'::character varying, 'Labs'::character varying])::text[]))),
    CONSTRAINT access_grant_check CHECK ((expires_on > granted_on)),
    CONSTRAINT access_grant_check1 CHECK (((revoked_on IS NULL) OR (revoked_on >= granted_on)))
);


--
-- Name: access_grant_grant_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.access_grant ALTER COLUMN grant_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.access_grant_grant_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: allergy; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.allergy (
    patient_id integer NOT NULL,
    substance character varying(100) NOT NULL,
    reaction character varying(100),
    severity character varying(10) NOT NULL,
    recorded_date date NOT NULL,
    CONSTRAINT allergy_severity_check CHECK (((severity)::text = ANY ((ARRAY['Mild'::character varying, 'Moderate'::character varying, 'Severe'::character varying])::text[])))
);


--
-- Name: diagnosis_code; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.diagnosis_code (
    icd_code character varying(10) NOT NULL,
    description character varying(200) NOT NULL,
    category character varying(60)
);


--
-- Name: encounter; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.encounter (
    encounter_id integer NOT NULL,
    patient_id integer NOT NULL,
    provider_id integer NOT NULL,
    facility_id integer NOT NULL,
    encounter_date timestamp without time zone NOT NULL,
    encounter_type character varying(12) NOT NULL,
    reason_for_visit text,
    notes text,
    CONSTRAINT encounter_encounter_type_check CHECK (((encounter_type)::text = ANY ((ARRAY['Checkup'::character varying, 'Follow-up'::character varying, 'Urgent'::character varying, 'Telehealth'::character varying])::text[])))
);


--
-- Name: encounter_diagnosis; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.encounter_diagnosis (
    encounter_id integer NOT NULL,
    icd_code character varying(10) NOT NULL,
    is_primary boolean DEFAULT false NOT NULL
);


--
-- Name: encounter_encounter_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.encounter ALTER COLUMN encounter_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.encounter_encounter_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: facility; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.facility (
    facility_id integer NOT NULL,
    name character varying(100) NOT NULL,
    facility_type character varying(10) NOT NULL,
    address character varying(150),
    city character varying(60) NOT NULL,
    state character(2) NOT NULL,
    phone character varying(20),
    CONSTRAINT facility_facility_type_check CHECK (((facility_type)::text = ANY ((ARRAY['Clinic'::character varying, 'Hospital'::character varying, 'Lab'::character varying])::text[])))
);


--
-- Name: facility_facility_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.facility ALTER COLUMN facility_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.facility_facility_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: lab_result; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lab_result (
    lab_result_id integer NOT NULL,
    encounter_id integer NOT NULL,
    test_name character varying(100) NOT NULL,
    result_value character varying(30) NOT NULL,
    unit character varying(20),
    reference_range character varying(30),
    flag character varying(10) NOT NULL,
    result_date date NOT NULL,
    CONSTRAINT lab_result_flag_check CHECK (((flag)::text = ANY ((ARRAY['Normal'::character varying, 'High'::character varying, 'Low'::character varying, 'Critical'::character varying])::text[])))
);


--
-- Name: lab_result_lab_result_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.lab_result ALTER COLUMN lab_result_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.lab_result_lab_result_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: medication; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.medication (
    medication_id integer NOT NULL,
    rxnorm_code character varying(10) NOT NULL,
    name character varying(100) NOT NULL,
    form character varying(30),
    strength character varying(30)
);


--
-- Name: medication_medication_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.medication ALTER COLUMN medication_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.medication_medication_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: patient; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.patient (
    patient_id integer NOT NULL,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    date_of_birth date NOT NULL,
    sex character varying(10) NOT NULL,
    email character varying(100) NOT NULL,
    phone character varying(20),
    password_hash character varying(255) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT patient_sex_check CHECK (((sex)::text = ANY ((ARRAY['Female'::character varying, 'Male'::character varying, 'Other'::character varying])::text[])))
);


--
-- Name: patient_patient_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.patient ALTER COLUMN patient_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.patient_patient_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: prescription; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prescription (
    prescription_id integer NOT NULL,
    encounter_id integer NOT NULL,
    medication_id integer NOT NULL,
    dosage character varying(50) NOT NULL,
    frequency character varying(50) NOT NULL,
    start_date date NOT NULL,
    end_date date,
    refills_remaining integer DEFAULT 0 NOT NULL,
    CONSTRAINT prescription_check CHECK (((end_date IS NULL) OR (end_date >= start_date))),
    CONSTRAINT prescription_refills_remaining_check CHECK ((refills_remaining >= 0))
);


--
-- Name: prescription_prescription_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.prescription ALTER COLUMN prescription_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.prescription_prescription_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: provider; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.provider (
    provider_id integer NOT NULL,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    specialty character varying(60) NOT NULL,
    license_number character varying(20) NOT NULL,
    email character varying(100) NOT NULL,
    password_hash character varying(255) NOT NULL
);


--
-- Name: provider_provider_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.provider ALTER COLUMN provider_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.provider_provider_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: access_grant; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.access_grant (grant_id, patient_id, provider_id, access_scope, granted_on, expires_on, revoked_on) FROM stdin;
1	1	1	Full	2025-01-21	2027-12-31	\N
2	1	5	Full	2025-03-13	2027-03-13	\N
3	1	4	Full	2025-02-22	2027-02-22	\N
4	2	3	Full	2024-12-09	2027-12-31	\N
5	3	10	Full	2024-12-24	2027-12-31	\N
6	3	12	Labs	2025-04-23	2027-04-23	\N
7	4	2	Full	2025-01-07	2027-12-31	\N
8	5	10	Full	2025-01-23	2027-12-31	\N
9	6	2	Full	2025-01-01	2027-12-31	\N
10	6	11	Labs	2025-03-09	2027-03-09	\N
11	7	10	Full	2024-12-14	2027-12-31	\N
12	7	5	Full	2024-12-27	2026-12-27	\N
13	8	3	Full	2024-12-13	2027-12-31	\N
14	8	8	Full	2025-01-13	2027-01-13	\N
15	9	7	Full	2024-12-01	2027-12-31	\N
16	10	10	Full	2025-01-23	2027-12-31	\N
17	11	3	Full	2024-12-20	2027-12-31	\N
18	12	3	Full	2024-12-08	2027-12-31	\N
19	13	3	Full	2024-12-26	2027-12-31	\N
20	14	7	Full	2025-01-11	2027-12-31	\N
21	14	4	Full	2025-05-11	2027-05-11	\N
22	15	1	Full	2024-12-08	2027-12-31	\N
23	16	1	Full	2025-01-12	2027-12-31	\N
24	16	8	Full	2025-04-19	2027-04-19	\N
25	16	4	Labs	2025-01-29	2027-01-29	\N
26	17	1	Full	2025-01-20	2027-12-31	\N
27	17	12	Visits	2025-04-25	2027-04-25	\N
28	18	3	Full	2025-01-22	2027-12-31	\N
29	18	5	Visits	2025-02-28	2027-02-28	\N
30	19	2	Full	2024-12-27	2027-12-31	\N
31	20	2	Full	2025-01-05	2027-12-31	\N
32	20	9	Visits	2025-02-27	2027-02-27	\N
33	21	1	Full	2025-01-29	2027-12-31	\N
34	21	4	Labs	2025-03-19	2027-03-19	\N
35	21	5	Full	2025-04-27	2027-04-27	\N
36	22	7	Full	2025-01-25	2027-12-31	\N
37	22	12	Full	2025-02-04	2027-02-04	\N
38	23	10	Full	2025-01-17	2027-12-31	\N
39	23	12	Visits	2025-03-07	2027-03-07	\N
40	23	4	Full	2025-04-30	2027-04-30	\N
41	24	10	Full	2024-12-30	2027-12-31	\N
42	24	11	Visits	2025-02-01	2027-02-01	\N
43	24	5	Visits	2025-03-21	2027-03-21	\N
44	25	1	Full	2025-01-15	2027-12-31	\N
45	25	4	Full	2025-05-08	2027-05-08	\N
46	26	7	Full	2024-12-29	2027-12-31	\N
47	27	2	Full	2025-01-08	2027-12-31	\N
48	27	11	Visits	2025-03-24	2027-03-24	\N
49	28	1	Full	2024-12-18	2027-12-31	\N
50	28	8	Visits	2025-04-01	2027-04-01	\N
51	28	11	Labs	2025-04-08	2027-04-08	\N
52	29	7	Full	2025-01-08	2027-12-31	\N
53	29	4	Labs	2025-04-08	2027-04-08	\N
54	30	2	Full	2025-01-18	2027-12-31	\N
55	6	7	Visits	2025-05-25	2025-06-24	\N
56	5	7	Visits	2025-06-02	2025-07-02	\N
57	16	7	Visits	2025-12-07	2026-01-06	\N
58	21	6	Visits	2025-07-14	2025-08-13	\N
59	4	6	Visits	2025-05-16	2025-06-15	\N
60	29	6	Visits	2026-04-04	2026-05-04	\N
61	8	7	Visits	2025-04-11	2025-05-11	\N
62	27	6	Visits	2025-11-14	2025-12-14	\N
63	25	6	Visits	2025-06-13	2025-07-13	\N
64	17	6	Visits	2025-03-20	2025-04-19	\N
65	12	6	Visits	2026-05-27	2026-06-26	\N
66	15	6	Visits	2025-08-21	2025-09-20	\N
67	13	6	Visits	2025-03-31	2025-04-30	\N
68	17	6	Labs	2025-07-30	2026-07-30	2025-09-22
69	20	11	Labs	2025-07-23	2026-07-23	2025-09-01
70	3	6	Medications	2025-05-31	2026-05-31	2025-09-16
71	28	12	Medications	2025-06-19	2026-06-19	2025-09-18
72	15	4	Medications	2025-03-01	2026-03-01	2025-04-22
73	1	2	Labs	2026-02-10	2027-02-10	\N
\.


--
-- Data for Name: allergy; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.allergy (patient_id, substance, reaction, severity, recorded_date) FROM stdin;
3	Ibuprofen	Stomach upset	Mild	2025-01-19
4	Eggs	Hives	Mild	2026-01-03
6	Eggs	Hives	Mild	2026-07-21
8	Shellfish	Anaphylaxis	Severe	2025-02-21
8	Latex	Skin irritation	Mild	2025-01-17
9	Latex	Skin irritation	Mild	2025-08-09
10	Codeine	Nausea	Mild	2026-02-25
11	Aspirin	Wheezing	Moderate	2025-12-18
12	Amoxicillin	Rash	Moderate	2026-01-18
12	Ibuprofen	Stomach upset	Mild	2026-03-22
13	Peanuts	Throat swelling	Severe	2026-06-16
15	Bee stings	Swelling	Moderate	2026-07-01
17	Codeine	Nausea	Mild	2026-07-06
18	Latex	Skin irritation	Mild	2025-11-20
19	Peanuts	Throat swelling	Severe	2025-07-03
22	Penicillin	Hives	Moderate	2026-05-18
23	Ibuprofen	Stomach upset	Mild	2025-06-28
23	Penicillin	Hives	Moderate	2025-11-16
24	Amoxicillin	Rash	Moderate	2025-01-27
26	Ibuprofen	Stomach upset	Mild	2026-04-11
26	Bee stings	Swelling	Moderate	2025-05-12
29	Sulfa drugs	Rash	Mild	2026-04-02
30	Bee stings	Swelling	Moderate	2025-05-04
1	Penicillin	Hives	Moderate	2025-02-14
1	Latex	Skin irritation	Mild	2026-10-30
\.


--
-- Data for Name: diagnosis_code; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.diagnosis_code (icd_code, description, category) FROM stdin;
Z00.00	Encounter for general adult medical examination without abnormal findings	Preventive
E11.9	Type 2 diabetes mellitus without complications	Endocrine
R73.03	Prediabetes	Endocrine
E03.9	Hypothyroidism, unspecified	Endocrine
E78.5	Hyperlipidemia, unspecified	Endocrine
E66.9	Obesity, unspecified	Endocrine
E55.9	Vitamin D deficiency, unspecified	Endocrine
I10	Essential (primary) hypertension	Circulatory
I48.91	Unspecified atrial fibrillation	Circulatory
J06.9	Acute upper respiratory infection, unspecified	Respiratory
J02.9	Acute pharyngitis, unspecified	Respiratory
J20.9	Acute bronchitis, unspecified	Respiratory
J45.909	Unspecified asthma, uncomplicated	Respiratory
R05.9	Cough, unspecified	Symptoms
U07.1	COVID-19	Infectious
K21.9	Gastro-esophageal reflux disease without esophagitis	Digestive
N39.0	Urinary tract infection, site not specified	Genitourinary
M54.50	Low back pain, unspecified	Musculoskeletal
G43.909	Migraine, unspecified, not intractable, without status migrainosus	Nervous
R51.9	Headache, unspecified	Symptoms
F41.1	Generalized anxiety disorder	Mental health
D64.9	Anemia, unspecified	Blood
\.


--
-- Data for Name: encounter; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.encounter (encounter_id, patient_id, provider_id, facility_id, encounter_date, encounter_type, reason_for_visit, notes) FROM stdin;
1	20	2	2	2025-01-09 15:00:00	Checkup	Annual physical	Routine yearly visit
2	16	1	1	2025-01-17 13:45:00	Checkup	Annual physical	Routine yearly visit
3	23	10	2	2025-01-28 11:15:00	Checkup	Annual physical	Routine yearly visit
4	17	1	1	2025-02-02 11:00:00	Checkup	Annual physical	Routine yearly visit
5	7	10	2	2025-02-08 15:15:00	Checkup	Annual physical	Routine yearly visit
6	22	7	6	2025-02-18 09:45:00	Checkup	Annual physical	Routine yearly visit
7	6	2	2	2025-02-20 15:15:00	Checkup	Annual physical	Routine yearly visit
8	24	10	2	2025-03-03 09:00:00	Checkup	Annual physical	Routine yearly visit
9	21	1	1	2025-03-15 13:45:00	Checkup	Annual physical	Routine yearly visit
10	17	6	3	2025-03-20 11:20:00	Urgent	Dry cough at night	Seen same day
11	19	2	2	2025-03-23 13:45:00	Checkup	Annual physical	Routine yearly visit
12	12	3	7	2025-03-27 16:15:00	Checkup	Annual physical	Routine yearly visit
13	13	6	3	2025-03-31 12:40:00	Urgent	Persistent cough for two weeks	Seen same day
14	30	2	2	2025-04-06 10:00:00	Checkup	Annual physical	Routine yearly visit
15	8	7	6	2025-04-11 15:05:00	Urgent	Dry cough at night	Seen same day
16	8	3	7	2025-04-26 12:00:00	Checkup	Annual physical	Routine yearly visit
17	11	3	7	2025-05-12 09:15:00	Checkup	Annual physical	Routine yearly visit
18	4	6	3	2025-05-16 12:50:00	Urgent	Persistent cough for two weeks	Seen same day
19	2	3	7	2025-05-22 08:15:00	Checkup	Annual physical	Routine yearly visit
20	6	7	6	2025-05-25 17:40:00	Urgent	Headache for three days	Seen same day
21	5	7	6	2025-06-02 10:40:00	Urgent	Sore throat, congestion and mild fever	Seen same day
22	21	5	2	2025-06-08 14:00:00	Telehealth	Specialist follow-up for type 2 diabetes mellitus without complications	Reviewed medications and recent labs
23	25	6	3	2025-06-13 12:40:00	Urgent	Sore throat, congestion and mild fever	Seen same day
24	18	5	2	2025-06-18 13:00:00	Follow-up	Specialist follow-up for hypothyroidism	Reviewed medications and recent labs
25	1	5	2	2025-06-30 11:30:00	Follow-up	Specialist follow-up for type 2 diabetes mellitus without complications	Reviewed medications and recent labs
26	28	1	1	2025-07-04 10:15:00	Checkup	Annual physical	Routine yearly visit
27	27	11	8	2025-07-07 09:30:00	Follow-up	Specialist follow-up for migraine	Reviewed medications and recent labs
28	21	6	3	2025-07-14 09:40:00	Urgent	Burning with urination	Seen same day
29	10	10	2	2025-07-16 10:30:00	Checkup	Annual physical	Routine yearly visit
30	18	3	7	2025-07-17 10:45:00	Checkup	Annual physical	Routine yearly visit
31	3	10	2	2025-07-19 11:15:00	Checkup	Annual physical	Routine yearly visit
32	14	7	6	2025-07-22 14:30:00	Checkup	Annual physical	Routine yearly visit
33	20	9	1	2025-07-24 12:00:00	Telehealth	Specialist follow-up for generalized anxiety disorder	Reviewed medications and recent labs
34	13	3	7	2025-08-07 16:00:00	Checkup	Annual physical	Routine yearly visit
35	1	1	1	2025-08-16 09:45:00	Checkup	Annual physical	Routine yearly visit
36	15	6	3	2025-08-21 12:40:00	Urgent	Dry cough at night	Seen same day
37	15	1	1	2025-08-25 09:45:00	Checkup	Annual physical	Routine yearly visit
38	9	7	6	2025-08-26 10:45:00	Checkup	Annual physical	Routine yearly visit
39	27	2	2	2025-08-26 11:15:00	Checkup	Annual physical	Routine yearly visit
40	26	7	6	2025-09-01 16:30:00	Checkup	Annual physical	Routine yearly visit
41	4	2	2	2025-09-14 13:15:00	Checkup	Annual physical	Routine yearly visit
42	16	8	8	2025-09-15 12:00:00	Follow-up	Specialist follow-up for unspecified asthma	Reviewed medications and recent labs
43	29	7	6	2025-09-17 16:15:00	Checkup	Annual physical	Routine yearly visit
44	25	1	1	2025-09-24 14:30:00	Checkup	Annual physical	Routine yearly visit
45	24	11	8	2025-10-06 12:30:00	Follow-up	Specialist follow-up for migraine	Reviewed medications and recent labs
46	25	4	4	2025-10-28 13:30:00	Telehealth	Specialist follow-up for essential (primary) hypertension	Reviewed medications and recent labs
47	23	4	4	2025-11-10 14:00:00	Follow-up	Specialist follow-up for unspecified atrial fibrillation	Reviewed medications and recent labs
48	27	6	3	2025-11-14 18:50:00	Urgent	Sore throat, congestion and mild fever	Seen same day
49	23	12	3	2025-11-24 12:00:00	Telehealth	Specialist follow-up for gastro-esophageal reflux disease without esophagitis	Reviewed medications and recent labs
50	7	5	2	2025-11-26 10:00:00	Follow-up	Specialist follow-up for type 2 diabetes mellitus without complications	Reviewed medications and recent labs
51	17	12	3	2025-12-06 11:00:00	Follow-up	Specialist follow-up for gastro-esophageal reflux disease without esophagitis	Reviewed medications and recent labs
52	16	7	6	2025-12-07 12:50:00	Urgent	Burning with urination	Seen same day
53	29	4	4	2025-12-21 15:30:00	Follow-up	Specialist follow-up for essential (primary) hypertension	Reviewed medications and recent labs
54	3	12	3	2025-12-30 09:30:00	Follow-up	Specialist follow-up for gastro-esophageal reflux disease without esophagitis	Reviewed medications and recent labs
55	22	7	6	2026-01-04 13:30:00	Checkup	Annual physical	Routine yearly visit
56	14	4	4	2026-01-05 10:30:00	Follow-up	Specialist follow-up for unspecified atrial fibrillation	Reviewed medications and recent labs
57	4	2	2	2026-02-02 10:30:00	Checkup	Annual physical	Routine yearly visit
58	17	1	1	2026-02-03 11:30:00	Checkup	Annual physical	Routine yearly visit
59	6	11	8	2026-02-18 11:00:00	Follow-up	Specialist follow-up for migraine	Reviewed medications and recent labs
60	27	2	2	2026-02-18 12:30:00	Checkup	Annual physical	Routine yearly visit
61	11	3	7	2026-02-18 15:45:00	Checkup	Annual physical	Routine yearly visit
62	24	10	2	2026-02-23 09:00:00	Checkup	Annual physical	Routine yearly visit
63	12	3	7	2026-02-28 16:45:00	Checkup	Annual physical	Routine yearly visit
64	15	1	1	2026-03-20 14:00:00	Checkup	Annual physical	Routine yearly visit
65	3	10	2	2026-04-02 16:45:00	Checkup	Annual physical	Routine yearly visit
66	13	3	7	2026-04-03 11:45:00	Checkup	Annual physical	Routine yearly visit
67	29	6	3	2026-04-04 15:50:00	Urgent	Sore throat, congestion and mild fever	Seen same day
68	7	10	2	2026-04-06 08:15:00	Checkup	Annual physical	Routine yearly visit
69	22	12	3	2026-04-11 10:00:00	Follow-up	Specialist follow-up for gastro-esophageal reflux disease without esophagitis	Reviewed medications and recent labs
70	20	2	2	2026-04-12 16:45:00	Checkup	Annual physical	Routine yearly visit
71	26	7	6	2026-05-04 10:30:00	Checkup	Annual physical	Routine yearly visit
72	8	3	7	2026-05-14 10:45:00	Checkup	Annual physical	Routine yearly visit
73	28	1	1	2026-05-24 08:45:00	Checkup	Annual physical	Routine yearly visit
74	12	6	3	2026-05-27 09:50:00	Urgent	Persistent cough for two weeks	Seen same day
75	24	5	2	2026-05-31 15:00:00	Follow-up	Specialist follow-up for hypothyroidism	Reviewed medications and recent labs
76	30	2	2	2026-06-03 11:15:00	Checkup	Annual physical	Routine yearly visit
77	29	7	6	2026-06-18 10:45:00	Checkup	Annual physical	Routine yearly visit
78	21	1	1	2026-06-19 13:00:00	Checkup	Annual physical	Routine yearly visit
79	10	10	2	2026-06-24 08:45:00	Checkup	Annual physical	Routine yearly visit
80	9	7	6	2026-07-03 09:00:00	Checkup	Annual physical	Routine yearly visit
81	5	10	2	2026-07-05 15:15:00	Checkup	Annual physical	Routine yearly visit
82	14	7	6	2026-07-10 13:30:00	Checkup	Annual physical	Routine yearly visit
83	25	1	1	2026-07-11 10:15:00	Checkup	Annual physical	Routine yearly visit
84	2	3	7	2026-07-12 11:15:00	Checkup	Annual physical	Routine yearly visit
85	18	3	7	2026-07-24 15:15:00	Checkup	Annual physical	Routine yearly visit
86	16	1	1	2026-08-01 16:15:00	Checkup	Annual physical	Routine yearly visit
87	28	11	8	2026-08-06 12:30:00	Follow-up	Specialist follow-up for migraine	Reviewed medications and recent labs
88	6	2	2	2026-08-12 13:00:00	Checkup	Annual physical	Routine yearly visit
89	16	4	4	2026-08-18 11:00:00	Follow-up	Specialist follow-up for essential (primary) hypertension	Reviewed medications and recent labs
90	8	8	8	2026-08-19 16:00:00	Telehealth	Specialist follow-up for unspecified asthma	Reviewed medications and recent labs
91	1	1	1	2026-08-22 09:00:00	Checkup	Annual physical	Routine yearly visit
92	28	8	8	2026-09-06 09:00:00	Follow-up	Specialist follow-up for unspecified asthma	Reviewed medications and recent labs
93	1	4	4	2026-09-06 16:30:00	Follow-up	Specialist follow-up for essential (primary) hypertension	Reviewed medications and recent labs
94	21	4	4	2026-09-15 08:30:00	Follow-up	Specialist follow-up for unspecified atrial fibrillation	Reviewed medications and recent labs
95	23	10	2	2026-09-19 13:45:00	Checkup	Annual physical	Routine yearly visit
96	19	2	2	2026-09-20 11:00:00	Checkup	Annual physical	Routine yearly visit
97	1	1	1	2026-08-22 09:00:00	Checkup	Annual physical	Duplicate entry, created in error
\.


--
-- Data for Name: encounter_diagnosis; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.encounter_diagnosis (encounter_id, icd_code, is_primary) FROM stdin;
35	Z00.00	t
35	E11.9	f
35	I10	f
35	E78.5	f
91	Z00.00	t
91	E11.9	f
91	I10	f
91	E78.5	f
25	E11.9	t
93	I10	t
19	Z00.00	t
84	Z00.00	t
31	Z00.00	t
31	K21.9	f
65	Z00.00	t
65	K21.9	f
54	K21.9	t
41	Z00.00	t
41	R73.03	f
57	Z00.00	t
57	R73.03	f
81	Z00.00	t
81	E55.9	f
7	Z00.00	t
7	G43.909	f
7	E78.5	f
88	Z00.00	t
88	G43.909	f
88	E78.5	f
59	G43.909	t
5	Z00.00	t
5	E11.9	f
68	Z00.00	t
68	E11.9	f
50	E11.9	t
16	Z00.00	t
16	J45.909	f
72	Z00.00	t
72	J45.909	f
90	J45.909	t
38	Z00.00	t
80	Z00.00	t
29	Z00.00	t
29	E66.9	f
79	Z00.00	t
79	E66.9	f
17	Z00.00	t
61	Z00.00	t
12	Z00.00	t
12	E66.9	f
63	Z00.00	t
63	E66.9	f
34	Z00.00	t
34	E78.5	f
66	Z00.00	t
66	E78.5	f
32	Z00.00	t
32	I48.91	f
82	Z00.00	t
82	I48.91	f
56	I48.91	t
37	Z00.00	t
37	E66.9	f
37	D64.9	f
64	Z00.00	t
64	E66.9	f
64	D64.9	f
2	Z00.00	t
2	J45.909	f
2	I10	f
2	R73.03	f
86	Z00.00	t
86	J45.909	f
86	I10	f
86	R73.03	f
42	J45.909	t
89	I10	t
4	Z00.00	t
4	K21.9	f
4	E78.5	f
58	Z00.00	t
58	K21.9	f
58	E78.5	f
51	K21.9	t
30	Z00.00	t
30	E03.9	f
30	E66.9	f
30	E78.5	f
85	Z00.00	t
85	E03.9	f
85	E66.9	f
85	E78.5	f
24	E03.9	t
11	Z00.00	t
11	E78.5	f
11	E66.9	f
96	Z00.00	t
96	E78.5	f
96	E66.9	f
1	Z00.00	t
1	F41.1	f
70	Z00.00	t
70	F41.1	f
33	F41.1	t
9	Z00.00	t
9	I48.91	f
9	E11.9	f
78	Z00.00	t
78	I48.91	f
78	E11.9	f
94	I48.91	t
22	E11.9	t
6	Z00.00	t
6	K21.9	f
6	E66.9	f
55	Z00.00	t
55	K21.9	f
55	E66.9	f
69	K21.9	t
3	Z00.00	t
3	K21.9	f
3	I48.91	f
3	E78.5	f
95	Z00.00	t
95	K21.9	f
95	I48.91	f
95	E78.5	f
49	K21.9	t
47	I48.91	t
8	Z00.00	t
8	E55.9	f
8	G43.909	f
8	E03.9	f
62	Z00.00	t
62	E55.9	f
62	G43.909	f
62	E03.9	f
45	G43.909	t
75	E03.9	t
44	Z00.00	t
44	I10	f
44	E55.9	f
83	Z00.00	t
83	I10	f
83	E55.9	f
46	I10	t
40	Z00.00	t
40	R73.03	f
71	Z00.00	t
71	R73.03	f
39	Z00.00	t
39	G43.909	f
39	R73.03	f
60	Z00.00	t
60	G43.909	f
60	R73.03	f
27	G43.909	t
26	Z00.00	t
26	J45.909	f
26	G43.909	f
73	Z00.00	t
73	J45.909	f
73	G43.909	f
92	J45.909	t
87	G43.909	t
43	Z00.00	t
43	M54.50	f
43	I10	f
43	E55.9	f
77	Z00.00	t
77	M54.50	f
77	I10	f
77	E55.9	f
53	I10	t
14	Z00.00	t
14	E66.9	f
76	Z00.00	t
76	E66.9	f
20	R51.9	t
21	J06.9	t
52	N39.0	t
28	N39.0	t
18	J20.9	t
18	R05.9	f
67	J06.9	t
15	R05.9	t
48	J06.9	t
23	J06.9	t
10	R05.9	t
74	J20.9	t
74	R05.9	f
36	R05.9	t
13	J20.9	t
13	R05.9	f
97	Z00.00	t
97	E11.9	f
97	I10	f
97	E78.5	f
\.


--
-- Data for Name: facility; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.facility (facility_id, name, facility_type, address, city, state, phone) FROM stdin;
1	Tempe Family Clinic	Clinic	1120 S Mill Ave	Tempe	AZ	480-555-0101
2	Mesa Primary Care Center	Clinic	455 W Main St	Mesa	AZ	480-555-0102
3	Desert Valley Hospital	Hospital	3200 N Central Ave	Phoenix	AZ	602-555-0103
4	Chandler Heart and Vascular	Clinic	870 W Ray Rd	Chandler	AZ	480-555-0104
5	Sonoran Diagnostic Lab	Lab	2150 E Baseline Rd	Tempe	AZ	480-555-0105
6	Scottsdale Urgent Care	Clinic	7400 E McDowell Rd	Scottsdale	AZ	480-555-0106
7	Gilbert Pediatrics and Family	Clinic	1600 E Williams Field Rd	Gilbert	AZ	480-555-0107
8	Valley Regional Medical Center	Hospital	500 E Thomas Rd	Phoenix	AZ	602-555-0108
\.


--
-- Data for Name: lab_result; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.lab_result (lab_result_id, encounter_id, test_name, result_value, unit, reference_range, flag, result_date) FROM stdin;
1	35	Complete blood count - WBC	10.0	10^3/uL	4.5-11.0	Normal	2025-08-17
2	35	HbA1c	5.0	%	4.0-5.6	Normal	2025-08-17
3	35	Glucose, fasting	90	mg/dL	70-99	Normal	2025-08-17
4	35	Basic metabolic panel - Potassium	3.7	mmol/L	3.5-5.1	Normal	2025-08-18
5	35	Creatinine	0.72	mg/dL	0.6-1.3	Normal	2025-08-18
6	35	LDL cholesterol	133	mg/dL	0-99	High	2025-08-16
7	35	Total cholesterol	165	mg/dL	0-199	Normal	2025-08-18
8	91	Complete blood count - WBC	13.6	10^3/uL	4.5-11.0	High	2026-08-24
9	91	HbA1c	9.1	%	4.0-5.6	Critical	2026-08-24
10	91	Glucose, fasting	87	mg/dL	70-99	Normal	2026-08-22
11	91	Basic metabolic panel - Potassium	4.5	mmol/L	3.5-5.1	Normal	2026-08-23
12	91	Creatinine	0.8	mg/dL	0.6-1.3	Normal	2026-08-24
13	91	LDL cholesterol	144	mg/dL	0-99	High	2026-08-22
14	91	Total cholesterol	222	mg/dL	0-199	High	2026-08-24
15	25	HbA1c	7.1	%	4.0-5.6	High	2025-07-02
16	25	Glucose, fasting	93	mg/dL	70-99	Normal	2025-06-30
17	93	Basic metabolic panel - Potassium	4.7	mmol/L	3.5-5.1	Normal	2026-09-08
18	93	Creatinine	1.02	mg/dL	0.6-1.3	Normal	2026-09-06
19	19	Complete blood count - WBC	7.1	10^3/uL	4.5-11.0	Normal	2025-05-24
20	84	Complete blood count - WBC	9.5	10^3/uL	4.5-11.0	Normal	2026-07-13
21	31	Complete blood count - WBC	10.2	10^3/uL	4.5-11.0	Normal	2025-07-20
22	65	Complete blood count - WBC	7.8	10^3/uL	4.5-11.0	Normal	2026-04-04
23	41	Complete blood count - WBC	9.1	10^3/uL	4.5-11.0	Normal	2025-09-16
24	41	HbA1c	5.4	%	4.0-5.6	Normal	2025-09-15
25	57	Complete blood count - WBC	12.9	10^3/uL	4.5-11.0	High	2026-02-02
26	57	HbA1c	4.9	%	4.0-5.6	Normal	2026-02-03
27	81	Complete blood count - WBC	5.2	10^3/uL	4.5-11.0	Normal	2026-07-06
28	81	Vitamin D, 25-hydroxy	40	ng/mL	30-100	Normal	2026-07-05
29	7	Complete blood count - WBC	6.0	10^3/uL	4.5-11.0	Normal	2025-02-20
30	7	LDL cholesterol	73	mg/dL	0-99	Normal	2025-02-20
31	7	Total cholesterol	226	mg/dL	0-199	High	2025-02-20
32	88	Complete blood count - WBC	10.2	10^3/uL	4.5-11.0	Normal	2026-08-12
33	88	LDL cholesterol	72	mg/dL	0-99	Normal	2026-08-13
34	88	Total cholesterol	183	mg/dL	0-199	Normal	2026-08-12
35	5	Complete blood count - WBC	5.7	10^3/uL	4.5-11.0	Normal	2025-02-09
36	5	HbA1c	5.2	%	4.0-5.6	Normal	2025-02-09
37	5	Glucose, fasting	90	mg/dL	70-99	Normal	2025-02-09
38	68	Complete blood count - WBC	12.3	10^3/uL	4.5-11.0	High	2026-04-08
39	68	HbA1c	4.9	%	4.0-5.6	Normal	2026-04-08
40	68	Glucose, fasting	175	mg/dL	70-99	High	2026-04-07
41	50	HbA1c	5.3	%	4.0-5.6	Normal	2025-11-28
42	50	Glucose, fasting	80	mg/dL	70-99	Normal	2025-11-26
43	16	Complete blood count - WBC	13.8	10^3/uL	4.5-11.0	High	2025-04-27
44	72	Complete blood count - WBC	11.7	10^3/uL	4.5-11.0	High	2026-05-14
45	38	Complete blood count - WBC	12.4	10^3/uL	4.5-11.0	High	2025-08-28
46	80	Complete blood count - WBC	10.1	10^3/uL	4.5-11.0	Normal	2026-07-03
47	29	Complete blood count - WBC	10.4	10^3/uL	4.5-11.0	Normal	2025-07-17
48	29	HbA1c	5.1	%	4.0-5.6	Normal	2025-07-18
49	79	Complete blood count - WBC	13.0	10^3/uL	4.5-11.0	High	2026-06-25
50	79	HbA1c	5.0	%	4.0-5.6	Normal	2026-06-25
51	17	Complete blood count - WBC	5.3	10^3/uL	4.5-11.0	Normal	2025-05-12
52	61	Complete blood count - WBC	12.7	10^3/uL	4.5-11.0	High	2026-02-19
53	12	Complete blood count - WBC	5.5	10^3/uL	4.5-11.0	Normal	2025-03-29
54	12	HbA1c	8.0	%	4.0-5.6	High	2025-03-28
55	63	Complete blood count - WBC	7.1	10^3/uL	4.5-11.0	Normal	2026-03-02
56	63	HbA1c	5.5	%	4.0-5.6	Normal	2026-03-01
57	34	Complete blood count - WBC	5.1	10^3/uL	4.5-11.0	Normal	2025-08-08
58	34	LDL cholesterol	188	mg/dL	0-99	High	2025-08-09
59	34	Total cholesterol	260	mg/dL	0-199	High	2025-08-09
60	66	Complete blood count - WBC	13.5	10^3/uL	4.5-11.0	High	2026-04-03
61	66	LDL cholesterol	71	mg/dL	0-99	Normal	2026-04-05
62	66	Total cholesterol	231	mg/dL	0-199	High	2026-04-04
63	32	Complete blood count - WBC	9.3	10^3/uL	4.5-11.0	Normal	2025-07-22
64	32	INR	1.0	ratio	0.8-1.1	Normal	2025-07-24
65	32	Hemoglobin	9.2	g/dL	12.0-17.5	Low	2025-07-22
66	82	Complete blood count - WBC	6.0	10^3/uL	4.5-11.0	Normal	2026-07-11
67	82	INR	1.5	ratio	0.8-1.1	High	2026-07-10
68	82	Hemoglobin	14.7	g/dL	12.0-17.5	Normal	2026-07-11
69	56	INR	1.3	ratio	0.8-1.1	High	2026-01-05
70	56	Hemoglobin	9.8	g/dL	12.0-17.5	Low	2026-01-06
71	37	Complete blood count - WBC	7.7	10^3/uL	4.5-11.0	Normal	2025-08-26
72	37	HbA1c	5.3	%	4.0-5.6	Normal	2025-08-25
73	37	Hemoglobin	15.1	g/dL	12.0-17.5	Normal	2025-08-25
74	37	Ferritin	113	ng/mL	15-200	Normal	2025-08-26
75	64	Complete blood count - WBC	12.5	10^3/uL	4.5-11.0	High	2026-03-21
76	64	HbA1c	7.8	%	4.0-5.6	High	2026-03-20
77	64	Hemoglobin	15.0	g/dL	12.0-17.5	Normal	2026-03-22
78	64	Ferritin	114	ng/mL	15-200	Normal	2026-03-21
79	2	Complete blood count - WBC	8.6	10^3/uL	4.5-11.0	Normal	2025-01-17
80	2	Basic metabolic panel - Potassium	4.1	mmol/L	3.5-5.1	Normal	2025-01-19
81	2	Creatinine	0.78	mg/dL	0.6-1.3	Normal	2025-01-18
82	2	HbA1c	5.6	%	4.0-5.6	Normal	2025-01-17
83	86	Complete blood count - WBC	12.7	10^3/uL	4.5-11.0	High	2026-08-02
84	86	Basic metabolic panel - Potassium	4.2	mmol/L	3.5-5.1	Normal	2026-08-03
85	86	Creatinine	1.69	mg/dL	0.6-1.3	High	2026-08-02
86	86	HbA1c	8.6	%	4.0-5.6	High	2026-08-03
87	89	Basic metabolic panel - Potassium	3.3	mmol/L	3.5-5.1	Low	2026-08-20
88	89	Creatinine	1.71	mg/dL	0.6-1.3	High	2026-08-18
89	4	Complete blood count - WBC	7.2	10^3/uL	4.5-11.0	Normal	2025-02-04
90	4	LDL cholesterol	80	mg/dL	0-99	Normal	2025-02-03
91	4	Total cholesterol	178	mg/dL	0-199	Normal	2025-02-04
92	58	Complete blood count - WBC	9.5	10^3/uL	4.5-11.0	Normal	2026-02-04
93	58	LDL cholesterol	95	mg/dL	0-99	Normal	2026-02-05
94	58	Total cholesterol	166	mg/dL	0-199	Normal	2026-02-05
95	30	Complete blood count - WBC	12.0	10^3/uL	4.5-11.0	High	2025-07-18
96	30	TSH	5.9	mIU/L	0.4-4.0	High	2025-07-19
97	30	HbA1c	5.3	%	4.0-5.6	Normal	2025-07-18
98	30	LDL cholesterol	98	mg/dL	0-99	Normal	2025-07-19
99	30	Total cholesterol	225	mg/dL	0-199	High	2025-07-19
100	85	Complete blood count - WBC	12.0	10^3/uL	4.5-11.0	High	2026-07-26
101	85	TSH	6.83	mIU/L	0.4-4.0	High	2026-07-26
102	85	HbA1c	7.8	%	4.0-5.6	High	2026-07-26
103	85	LDL cholesterol	134	mg/dL	0-99	High	2026-07-24
104	85	Total cholesterol	182	mg/dL	0-199	Normal	2026-07-25
105	24	TSH	1.17	mIU/L	0.4-4.0	Normal	2025-06-20
106	11	Complete blood count - WBC	12.8	10^3/uL	4.5-11.0	High	2025-03-24
107	11	LDL cholesterol	85	mg/dL	0-99	Normal	2025-03-24
108	11	Total cholesterol	224	mg/dL	0-199	High	2025-03-23
109	11	HbA1c	5.4	%	4.0-5.6	Normal	2025-03-24
110	96	Complete blood count - WBC	7.7	10^3/uL	4.5-11.0	Normal	2026-09-20
111	96	LDL cholesterol	85	mg/dL	0-99	Normal	2026-09-21
112	96	Total cholesterol	168	mg/dL	0-199	Normal	2026-09-21
113	96	HbA1c	7.4	%	4.0-5.6	High	2026-09-21
114	1	Complete blood count - WBC	5.6	10^3/uL	4.5-11.0	Normal	2025-01-10
115	70	Complete blood count - WBC	12.0	10^3/uL	4.5-11.0	High	2026-04-14
116	9	Complete blood count - WBC	11.6	10^3/uL	4.5-11.0	High	2025-03-15
117	9	INR	1.5	ratio	0.8-1.1	High	2025-03-17
118	9	Hemoglobin	12.7	g/dL	12.0-17.5	Normal	2025-03-16
119	9	HbA1c	9.2	%	4.0-5.6	Critical	2025-03-16
120	9	Glucose, fasting	89	mg/dL	70-99	Normal	2025-03-17
121	78	Complete blood count - WBC	5.1	10^3/uL	4.5-11.0	Normal	2026-06-20
122	78	INR	0.9	ratio	0.8-1.1	Normal	2026-06-19
123	78	Hemoglobin	10.2	g/dL	12.0-17.5	Low	2026-06-20
124	78	HbA1c	5.0	%	4.0-5.6	Normal	2026-06-20
125	78	Glucose, fasting	95	mg/dL	70-99	Normal	2026-06-21
126	94	INR	1.3	ratio	0.8-1.1	High	2026-09-15
127	94	Hemoglobin	9.7	g/dL	12.0-17.5	Low	2026-09-15
128	22	HbA1c	6.7	%	4.0-5.6	High	2025-06-09
129	22	Glucose, fasting	76	mg/dL	70-99	Normal	2025-06-08
130	6	Complete blood count - WBC	6.5	10^3/uL	4.5-11.0	Normal	2025-02-19
131	6	HbA1c	7.5	%	4.0-5.6	High	2025-02-19
132	55	Complete blood count - WBC	12.9	10^3/uL	4.5-11.0	High	2026-01-04
133	55	HbA1c	8.4	%	4.0-5.6	High	2026-01-06
134	3	Complete blood count - WBC	11.6	10^3/uL	4.5-11.0	High	2025-01-29
135	3	INR	1.0	ratio	0.8-1.1	Normal	2025-01-29
136	3	Hemoglobin	15.2	g/dL	12.0-17.5	Normal	2025-01-28
137	3	LDL cholesterol	163	mg/dL	0-99	High	2025-01-28
138	3	Total cholesterol	198	mg/dL	0-199	Normal	2025-01-29
139	95	Complete blood count - WBC	5.2	10^3/uL	4.5-11.0	Normal	2026-09-21
140	95	INR	1.0	ratio	0.8-1.1	Normal	2026-09-21
141	95	Hemoglobin	9.9	g/dL	12.0-17.5	Low	2026-09-21
142	95	LDL cholesterol	79	mg/dL	0-99	Normal	2026-09-20
143	95	Total cholesterol	233	mg/dL	0-199	High	2026-09-21
144	47	INR	1.1	ratio	0.8-1.1	Normal	2025-11-11
145	47	Hemoglobin	13.6	g/dL	12.0-17.5	Normal	2025-11-12
146	8	Complete blood count - WBC	12.7	10^3/uL	4.5-11.0	High	2025-03-04
147	8	Vitamin D, 25-hydroxy	21	ng/mL	30-100	Low	2025-03-05
148	8	TSH	1.51	mIU/L	0.4-4.0	Normal	2025-03-05
149	62	Complete blood count - WBC	7.9	10^3/uL	4.5-11.0	Normal	2026-02-23
150	62	Vitamin D, 25-hydroxy	17	ng/mL	30-100	Low	2026-02-24
151	62	TSH	8.98	mIU/L	0.4-4.0	High	2026-02-23
152	75	TSH	2.03	mIU/L	0.4-4.0	Normal	2026-05-31
153	44	Complete blood count - WBC	8.4	10^3/uL	4.5-11.0	Normal	2025-09-26
154	44	Basic metabolic panel - Potassium	5.0	mmol/L	3.5-5.1	Normal	2025-09-24
155	44	Creatinine	1.47	mg/dL	0.6-1.3	High	2025-09-24
156	44	Vitamin D, 25-hydroxy	47	ng/mL	30-100	Normal	2025-09-25
157	83	Complete blood count - WBC	12.2	10^3/uL	4.5-11.0	High	2026-07-13
158	83	Basic metabolic panel - Potassium	3.2	mmol/L	3.5-5.1	Low	2026-07-13
159	83	Creatinine	0.81	mg/dL	0.6-1.3	Normal	2026-07-12
160	83	Vitamin D, 25-hydroxy	53	ng/mL	30-100	Normal	2026-07-12
161	46	Basic metabolic panel - Potassium	3.2	mmol/L	3.5-5.1	Low	2025-10-29
162	46	Creatinine	1.2	mg/dL	0.6-1.3	Normal	2025-10-30
163	40	Complete blood count - WBC	5.4	10^3/uL	4.5-11.0	Normal	2025-09-01
164	40	HbA1c	5.3	%	4.0-5.6	Normal	2025-09-02
165	71	Complete blood count - WBC	9.0	10^3/uL	4.5-11.0	Normal	2026-05-05
166	71	HbA1c	8.5	%	4.0-5.6	High	2026-05-05
167	39	Complete blood count - WBC	9.2	10^3/uL	4.5-11.0	Normal	2025-08-26
168	39	HbA1c	5.5	%	4.0-5.6	Normal	2025-08-27
169	60	Complete blood count - WBC	9.8	10^3/uL	4.5-11.0	Normal	2026-02-20
170	60	HbA1c	5.3	%	4.0-5.6	Normal	2026-02-19
171	26	Complete blood count - WBC	10.3	10^3/uL	4.5-11.0	Normal	2025-07-05
172	73	Complete blood count - WBC	8.5	10^3/uL	4.5-11.0	Normal	2026-05-25
173	43	Complete blood count - WBC	8.6	10^3/uL	4.5-11.0	Normal	2025-09-17
174	43	Basic metabolic panel - Potassium	4.8	mmol/L	3.5-5.1	Normal	2025-09-19
175	43	Creatinine	1.05	mg/dL	0.6-1.3	Normal	2025-09-19
176	43	Vitamin D, 25-hydroxy	60	ng/mL	30-100	Normal	2025-09-19
177	77	Complete blood count - WBC	12.3	10^3/uL	4.5-11.0	High	2026-06-18
178	77	Basic metabolic panel - Potassium	3.4	mmol/L	3.5-5.1	Low	2026-06-20
179	77	Creatinine	0.84	mg/dL	0.6-1.3	Normal	2026-06-18
180	77	Vitamin D, 25-hydroxy	44	ng/mL	30-100	Normal	2026-06-20
181	53	Basic metabolic panel - Potassium	3.0	mmol/L	3.5-5.1	Low	2025-12-23
182	53	Creatinine	0.71	mg/dL	0.6-1.3	Normal	2025-12-23
183	14	Complete blood count - WBC	12.9	10^3/uL	4.5-11.0	High	2025-04-08
184	14	HbA1c	7.1	%	4.0-5.6	High	2025-04-08
185	76	Complete blood count - WBC	9.7	10^3/uL	4.5-11.0	Normal	2026-06-04
186	76	HbA1c	7.8	%	4.0-5.6	High	2026-06-04
187	52	Urinalysis - Leukocyte esterase	Positive	\N	Negative	High	2025-12-09
188	52	Urine culture	>100000	CFU/mL	<10000	High	2025-12-08
189	28	Urinalysis - Leukocyte esterase	Positive	\N	Negative	High	2025-07-15
190	28	Urine culture	<10000	CFU/mL	<10000	Normal	2025-07-15
191	97	Complete blood count - WBC	13.6	10^3/uL	4.5-11.0	High	2026-08-24
192	97	HbA1c	9.1	%	4.0-5.6	Critical	2026-08-24
193	97	Glucose, fasting	87	mg/dL	70-99	Normal	2026-08-22
\.


--
-- Data for Name: medication; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.medication (medication_id, rxnorm_code, name, form, strength) FROM stdin;
1	861007	Metformin hydrochloride	Oral Tablet	500 MG
2	314076	Lisinopril	Oral Tablet	10 MG
3	197361	Amlodipine	Oral Tablet	5 MG
4	617310	Atorvastatin	Oral Tablet	20 MG
5	308191	Amoxicillin	Oral Capsule	500 MG
6	197805	Ibuprofen	Oral Tablet	400 MG
7	198440	Acetaminophen	Oral Tablet	500 MG
8	966221	Levothyroxine sodium	Oral Tablet	0.05 MG
9	198051	Omeprazole	Delayed Release Oral Capsule	20 MG
10	312941	Sertraline	Oral Tablet	50 MG
11	310798	Hydrochlorothiazide	Oral Tablet	25 MG
12	308460	Azithromycin	Oral Tablet	250 MG
13	1014678	Cetirizine hydrochloride	Oral Tablet	10 MG
14	312615	Prednisone	Oral Tablet	20 MG
15	313161	Sumatriptan	Oral Tablet	50 MG
16	310325	Ferrous sulfate	Oral Tablet	325 MG
17	1364445	Apixaban	Oral Tablet	5 MG
\.


--
-- Data for Name: patient; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.patient (patient_id, first_name, last_name, date_of_birth, sex, email, phone, password_hash, is_active) FROM stdin;
1	Zoe	Martin	1969-10-12	Female	zoe.martin@example.com	480-555-2986	$2b$12$3YfJtyWc0fDq4p.d/Eb.BH82A1d7jPWbhtHQV/WXlrUKq.vnGHoI8	t
2	Liam	Wilson	1981-03-19	Male	liam.wilson@example.com	\N	$2b$12$85R.1TcmmDCEm/xq1/EGH4DcA8HKPlheh5NdSbsdZkJ9qhLjgHOYN	t
3	Omar	Thompson	1958-09-26	Male	omar.thompson@example.com	480-555-4628	$2b$12$PIzoyoCzxyVB0nxC.Y4t/Zu.vNbJOlQX5MJG.iS6W/b7U0oD0GS5O	t
4	Priya	Hill	1971-10-21	Female	priya.hill@example.com	480-555-3287	$2b$12$cJRS8jSmt13kQ5G7jazpkLzmrOlw62Nrz/wB9NXJ4AfayxTbmgWsW	t
5	Arjun	Davis	1952-09-14	Male	arjun.davis@example.com	480-555-9002	$2b$12$As95uiuSrx5lwpMd4YOTIFKAyBWefCjZ6.SQ7TdYSNpo4jChhNx1m	t
6	Olivia	Harris	1982-10-30	Female	olivia.harris@example.com	480-555-2638	$2b$12$ozzALnnHbJm1kF4F7xpghaegzRJPAH1oi9Zp27OO3i5XnJQwp83Gn	t
7	Lucas	Thomas	1979-03-27	Male	lucas.thomas@example.com	480-555-3523	$2b$12$6ftvKy1WIcGakJJ9LrboyPSe1h9hZy3a4NWCeGf0bhUSrPisdZA41	t
8	Lucas	Taylor	1974-01-28	Male	lucas.taylor@example.com	\N	$2b$12$.7yY2QNFDWezAVuQLeTH62D1H5h8QUC7d11BkJiM8Io9t21ZDhJpm	t
9	Ryan	Jones	1981-08-28	Male	ryan.jones@example.com	480-555-8467	$2b$12$aSFhmu2Aj1aAdy44DaCqugF2pqrhkD3I7KZecOAo0CaBF3wmZX11c	t
10	Sophia	Martinez	1999-08-17	Female	sophia.martinez@example.com	480-555-6845	$2b$12$xu516RBQ/VB5foiqfaUiHhBY9Y7qqRo6RIFJRcuV4B4ShZuIpsWfO	t
11	Lucas	Garcia	1979-01-02	Male	lucas.garcia@example.com	\N	$2b$12$vrqHeECFeISIKr5cLvKTiAm1UP2i81Ki3ErvQQQurUnAZzH.2QfYt	t
12	Logan	Williams	1976-05-07	Male	logan.williams@example.com	480-555-1483	$2b$12$mRE8QqIfNYOOAwwCse6uH7IvBbrFnBHpsHJgkFcY1ugZzFHRLsqpJ	t
13	Ava	Anderson	2000-12-30	Female	ava.anderson@example.com	\N	$2b$12$PMH3/4dLSBV/9glhGj0ZXssxcuqw1v7LorF.z2Mm5ThGn2TFy9.VI	t
14	Liam	Lewis	1993-07-25	Male	liam.lewis@example.com	480-555-9858	$2b$12$Dd4vuSjDralp7kHw12iQm912IIJKiinmaCdYEy1DlVcyQ3LHEfTvq	t
15	Arjun	Scott	1992-11-06	Male	arjun.scott@example.com	480-555-6274	$2b$12$z90Q4fsDo/xErqD5TMuH.ZO8xAahI3xwL3IfJh4AQn1gmDXiRgp26	t
16	Carlos	Smith	1998-01-19	Male	carlos.smith@example.com	\N	$2b$12$E7.GDLZqR1du.ugIJeSLYecQzCv08UviVtdjcCSDYTY64dB4gQDxl	t
17	Liam	Jackson	1964-05-14	Male	liam.jackson@example.com	\N	$2b$12$4wBMFbXmfDUOpVkmSpGFAgIPxECfk3Uln1jKclyUwcVDYZJPp1JKe	t
18	Ethan	Moore	1957-04-29	Male	ethan.moore@example.com	\N	$2b$12$8c1i7R5RdzOqRUIy1IqI8Fn2zt3d4/dP47pK35z2zQ6FlIc0dYwK8	f
19	Ryan	Clark	2001-06-11	Male	ryan.clark@example.com	480-555-2183	$2b$12$11UblnTVVhOK9L5VMhCKIPmCYnLjUAt8HnBhgFYdrnBCS/tDxnKvt	t
20	Lucas	White	1980-07-23	Male	lucas.white@example.com	480-555-4547	$2b$12$iveO78LXcHdnyQmtuSWZ2cvcrwK0HrzoXTAG.054GsqKrPJptdECQ	t
21	Olivia	Young	1952-02-21	Female	olivia.young@example.com	480-555-9161	$2b$12$TDBYC42V6x2hdSXh5l.2V/UERvlF0d7YPAB.cR0fYOnEBy3SbLJ5q	t
22	Mia	Adams	1991-04-24	Female	mia.adams@example.com	480-555-1572	$2b$12$uxIXtIXnoKQYjXeMWMGzUKvEkVISiW3xDJnfFuwsx4A/m31Jd2KKL	t
23	Emma	Allen	1959-12-21	Female	emma.allen@example.com	480-555-5955	$2b$12$zG/Q2B0gqkk2OM4P/CSSNCpOZ4EZtMM62oG/jz2InFZZphiEOcKj0	t
24	Zoe	Miller	1963-11-03	Other	zoe.miller@example.com	480-555-5045	$2b$12$sJYZ7.KzYy5qBYGbNeoeE0dR8qSmm9Rc6rbW2s8HB9gQfCawqezno	t
25	Lily	Brown	1972-11-01	Female	lily.brown@example.com	480-555-3563	$2b$12$nooEL/n9x.UaNVefV0LiS4IsjU.pRcyeFQnJGZ6nL6GVv0nLmBnWu	t
26	Priya	Johnson	1971-07-12	Female	priya.johnson@example.com	480-555-9353	$2b$12$Ne580jWGlS7YhgwCINycwo6w292ycm8ujYbRUOLSp8OdS60r2OoNl	t
27	Lily	Wright	1990-05-25	Female	lily.wright@example.com	480-555-9195	$2b$12$qPfciZXDP2vgx4.0GC.OrH5AseBdNcftXXT1HU6MPk4t100pxp.oV	f
28	Noah	Robinson	1982-01-16	Other	noah.robinson@example.com	480-555-2248	$2b$12$moxIyaiWPayY/G/ISzTpWiwn25/Mn5j.Ke3Il/LWfSbRnlvGyyZ3S	t
29	Logan	Torres	1993-02-19	Male	logan.torres@example.com	\N	$2b$12$lFckvKoRaIk7dFDJ6fcFv1pS9/cMQf8ANkZPHQCa2FnalEXTIrncy	t
30	Zoe	Lopez	1953-01-27	Female	zoe.lopez@example.com	480-555-8953	$2b$12$IOJ4fyfQogxWQjRXF4xd0aiKCcgOggX3foQLt7ASHJ0YFnJ42Or2e	t
\.


--
-- Data for Name: prescription; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.prescription (prescription_id, encounter_id, medication_id, dosage, frequency, start_date, end_date, refills_remaining) FROM stdin;
1	35	1	500 mg	Twice daily	2025-08-16	2026-08-16	1
2	35	2	10 mg	Once daily	2025-08-16	2026-08-16	4
3	35	4	20 mg	Once daily at bedtime	2025-08-16	2026-08-16	2
4	91	1	500 mg	Twice daily	2026-08-22	\N	4
5	91	2	10 mg	Once daily	2026-08-22	\N	1
6	91	11	25 mg	Once daily	2026-08-22	\N	5
7	91	4	20 mg	Once daily at bedtime	2026-08-22	\N	4
8	25	1	500 mg	Twice daily	2025-06-30	\N	5
9	93	2	10 mg	Once daily	2026-09-06	\N	2
10	31	9	20 mg	Once daily before breakfast	2025-07-19	2026-07-19	5
11	65	9	20 mg	Once daily before breakfast	2026-04-02	\N	3
12	54	9	20 mg	Once daily before breakfast	2025-12-30	\N	1
13	7	15	50 mg	As needed, max 2 per day	2025-02-20	2026-02-20	0
14	7	4	20 mg	Once daily at bedtime	2025-02-20	2026-02-20	0
15	88	15	50 mg	As needed, max 2 per day	2026-08-12	\N	0
16	88	4	20 mg	Once daily at bedtime	2026-08-12	\N	4
17	59	15	50 mg	As needed, max 2 per day	2026-02-18	\N	1
18	5	1	500 mg	Twice daily	2025-02-08	2026-02-08	0
19	68	1	500 mg	Twice daily	2026-04-06	\N	1
20	50	1	500 mg	Twice daily	2025-11-26	\N	5
21	90	14	20 mg	Once daily for 5 days	2026-08-19	\N	2
22	34	4	20 mg	Once daily at bedtime	2025-08-07	2026-08-07	5
23	66	4	20 mg	Once daily at bedtime	2026-04-03	\N	2
24	32	17	5 mg	Twice daily	2025-07-22	2026-07-22	2
25	82	17	5 mg	Twice daily	2026-07-10	\N	1
26	56	17	5 mg	Twice daily	2026-01-05	\N	3
27	37	16	325 mg	Once daily	2025-08-25	2026-08-25	2
28	64	16	325 mg	Once daily	2026-03-20	\N	3
29	2	2	10 mg	Once daily	2025-01-17	2026-01-17	1
30	86	2	10 mg	Once daily	2026-08-01	\N	1
31	86	11	25 mg	Once daily	2026-08-01	\N	4
32	42	14	20 mg	Once daily for 5 days	2025-09-15	\N	5
33	89	2	10 mg	Once daily	2026-08-18	\N	4
34	4	9	20 mg	Once daily before breakfast	2025-02-02	2026-02-02	2
35	4	4	20 mg	Once daily at bedtime	2025-02-02	2026-02-02	5
36	58	9	20 mg	Once daily before breakfast	2026-02-03	\N	3
37	58	4	20 mg	Once daily at bedtime	2026-02-03	\N	3
38	51	9	20 mg	Once daily before breakfast	2025-12-06	\N	4
39	30	8	50 mcg	Once daily before breakfast	2025-07-17	2026-07-17	5
40	30	4	20 mg	Once daily at bedtime	2025-07-17	2026-07-17	0
41	85	8	50 mcg	Once daily before breakfast	2026-07-24	\N	3
42	85	4	20 mg	Once daily at bedtime	2026-07-24	\N	5
43	24	8	50 mcg	Once daily before breakfast	2025-06-18	\N	2
44	11	4	20 mg	Once daily at bedtime	2025-03-23	2026-03-23	3
45	96	4	20 mg	Once daily at bedtime	2026-09-20	\N	3
46	1	10	50 mg	Once daily	2025-01-09	2026-01-09	2
47	70	10	50 mg	Once daily	2026-04-12	\N	0
48	33	10	50 mg	Once daily	2025-07-24	\N	1
49	9	17	5 mg	Twice daily	2025-03-15	2026-03-15	5
50	9	1	500 mg	Twice daily	2025-03-15	2026-03-15	2
51	78	17	5 mg	Twice daily	2026-06-19	\N	0
52	78	1	500 mg	Twice daily	2026-06-19	\N	5
53	94	17	5 mg	Twice daily	2026-09-15	\N	2
54	22	1	500 mg	Twice daily	2025-06-08	\N	3
55	6	9	20 mg	Once daily before breakfast	2025-02-18	2026-02-18	5
56	55	9	20 mg	Once daily before breakfast	2026-01-04	\N	1
57	69	9	20 mg	Once daily before breakfast	2026-04-11	\N	2
58	3	9	20 mg	Once daily before breakfast	2025-01-28	2026-01-28	0
59	3	17	5 mg	Twice daily	2025-01-28	2026-01-28	4
60	3	4	20 mg	Once daily at bedtime	2025-01-28	2026-01-28	1
61	95	9	20 mg	Once daily before breakfast	2026-09-19	\N	2
62	95	17	5 mg	Twice daily	2026-09-19	\N	3
63	95	4	20 mg	Once daily at bedtime	2026-09-19	\N	3
64	49	9	20 mg	Once daily before breakfast	2025-11-24	\N	4
65	47	17	5 mg	Twice daily	2025-11-10	\N	5
66	8	15	50 mg	As needed, max 2 per day	2025-03-03	2026-03-03	3
67	8	8	50 mcg	Once daily before breakfast	2025-03-03	2026-03-03	2
68	62	15	50 mg	As needed, max 2 per day	2026-02-23	\N	1
69	62	8	50 mcg	Once daily before breakfast	2026-02-23	\N	5
70	45	15	50 mg	As needed, max 2 per day	2025-10-06	\N	2
71	75	8	50 mcg	Once daily before breakfast	2026-05-31	\N	5
72	44	2	10 mg	Once daily	2025-09-24	2026-09-24	1
73	83	2	10 mg	Once daily	2026-07-11	\N	2
74	83	11	25 mg	Once daily	2026-07-11	\N	5
75	46	2	10 mg	Once daily	2025-10-28	\N	4
76	39	15	50 mg	As needed, max 2 per day	2025-08-26	2026-08-26	2
77	60	15	50 mg	As needed, max 2 per day	2026-02-18	\N	5
78	27	15	50 mg	As needed, max 2 per day	2025-07-07	\N	5
79	26	15	50 mg	As needed, max 2 per day	2025-07-04	2026-07-04	3
80	73	15	50 mg	As needed, max 2 per day	2026-05-24	\N	0
81	92	14	20 mg	Once daily for 5 days	2026-09-06	\N	1
82	87	15	50 mg	As needed, max 2 per day	2026-08-06	\N	5
83	43	2	10 mg	Once daily	2025-09-17	2026-09-17	3
84	77	2	10 mg	Once daily	2026-06-18	\N	5
85	77	11	25 mg	Once daily	2026-06-18	\N	4
86	53	2	10 mg	Once daily	2025-12-21	\N	1
87	20	6	400 mg	Every 8 hours as needed	2025-05-25	2025-06-04	0
88	21	7	500 mg	Every 6 hours as needed	2025-06-02	2025-06-12	0
89	18	12	250 mg	Once daily for 5 days	2025-05-16	2025-05-26	0
90	67	7	500 mg	Every 6 hours as needed	2026-04-04	2026-04-14	0
91	15	13	10 mg	Once daily	2025-04-11	2025-04-21	0
92	48	7	500 mg	Every 6 hours as needed	2025-11-14	2025-11-24	0
93	23	7	500 mg	Every 6 hours as needed	2025-06-13	2025-06-23	0
94	10	13	10 mg	Once daily	2025-03-20	2025-03-30	0
95	74	12	250 mg	Once daily for 5 days	2026-05-27	2026-06-06	0
96	36	13	10 mg	Once daily	2025-08-21	2025-08-31	0
97	13	12	250 mg	Once daily for 5 days	2025-03-31	2025-04-10	0
98	97	1	500 mg	Twice daily	2026-08-22	\N	4
99	97	2	10 mg	Once daily	2026-08-22	\N	1
\.


--
-- Data for Name: provider; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.provider (provider_id, first_name, last_name, specialty, license_number, email, password_hash) FROM stdin;
1	Maria	Gonzalez	Family Medicine	AZ-DO-10234	mgonzalez@pchr-providers.example.org	$2b$12$7wK6cnEh37xjzkX78zNI/CPoVKIlrmbRr5UIwBJCZ8bmnkqsliu3f
2	David	Chen	Internal Medicine	AZ-MD-18153	dchen@pchr-providers.example.org	$2b$12$/qZyilnKNHBDSsyymc9YlO0sWnaWSjAf3Kaij0D1aQPA.DHEkuWQj
3	Aisha	Patel	Family Medicine	AZ-DO-26072	apatel@pchr-providers.example.org	$2b$12$1ZCqdTXzXdGxYistXnJjyexBpLMiVnIiMFtGJoAmbINtw86flh/cI
4	Robert	Kim	Cardiology	AZ-MD-33991	rkim@pchr-providers.example.org	$2b$12$E2E6Qr6gaQYnwjyPhnhkgaKEzlJd0wK1iEtKIXpNvMJko0U4X.6gO
5	Emily	Nguyen	Endocrinology	AZ-MD-41910	enguyen@pchr-providers.example.org	$2b$12$n3pfafsWZ3wXGTdNVI88./Yt6jxgvFtlq0fwNfK.SAgWp8Ol7gIm0
6	James	Walker	Emergency Medicine	AZ-MD-49829	jwalker@pchr-providers.example.org	$2b$12$Z8D/Z/5f6h9dm66ImHQJqa4RJxHUIMdiH7TcJbQonuT75BeuyljBp
7	Sofia	Ramirez	Nurse Practitioner	AZ-NP-57748	sramirez@pchr-providers.example.org	$2b$12$XWZcgnUz/YDyklMI5TQP76Y7HL6VKbC4sOk1tSW6Ogia4I/.P7Hx7
8	Michael	Brooks	Pulmonology	AZ-DO-65667	mbrooks@pchr-providers.example.org	$2b$12$yPX6a/slKtKppNoPNRsshDTG8a9W91pgVxs2djqKpzRS8TTcLJYi5
9	Hannah	Lee	Psychiatry	AZ-MD-73586	hlee@pchr-providers.example.org	$2b$12$xR6e8h5SNn56c3/OmSAvsxor2K57zKwXDgC3VgO30kbvL2AhOpGD9
10	Daniel	Okafor	Internal Medicine	AZ-MD-81505	dokafor@pchr-providers.example.org	$2b$12$m/cCn3x12Vq5mYauQaRalRy84zv8wtkfR0Xmu3lZbUET.zDwXoFZg
11	Laura	Fischer	Neurology	AZ-MD-89424	lfischer@pchr-providers.example.org	$2b$12$.vAqyLEsiC/wG8k2JZoYSzitk.V4OG0XmtqFRONYSsJrYsyMgSCU7
12	Kevin	Singh	Gastroenterology	AZ-DO-97343	ksingh@pchr-providers.example.org	$2b$12$njRKJXq37NdCMBgVShv7icQ9fSYR35ONF/qVAxw/wBEx/Q.w4BOhd
\.


--
-- Name: access_grant_grant_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.access_grant_grant_id_seq', 73, true);


--
-- Name: encounter_encounter_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.encounter_encounter_id_seq', 97, true);


--
-- Name: facility_facility_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.facility_facility_id_seq', 8, true);


--
-- Name: lab_result_lab_result_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.lab_result_lab_result_id_seq', 193, true);


--
-- Name: medication_medication_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.medication_medication_id_seq', 17, true);


--
-- Name: patient_patient_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.patient_patient_id_seq', 30, true);


--
-- Name: prescription_prescription_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.prescription_prescription_id_seq', 99, true);


--
-- Name: provider_provider_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.provider_provider_id_seq', 12, true);


--
-- Name: access_grant access_grant_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_grant
    ADD CONSTRAINT access_grant_pkey PRIMARY KEY (grant_id);


--
-- Name: allergy allergy_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.allergy
    ADD CONSTRAINT allergy_pkey PRIMARY KEY (patient_id, substance);


--
-- Name: diagnosis_code diagnosis_code_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diagnosis_code
    ADD CONSTRAINT diagnosis_code_pkey PRIMARY KEY (icd_code);


--
-- Name: encounter_diagnosis encounter_diagnosis_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.encounter_diagnosis
    ADD CONSTRAINT encounter_diagnosis_pkey PRIMARY KEY (encounter_id, icd_code);


--
-- Name: encounter encounter_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.encounter
    ADD CONSTRAINT encounter_pkey PRIMARY KEY (encounter_id);


--
-- Name: facility facility_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.facility
    ADD CONSTRAINT facility_pkey PRIMARY KEY (facility_id);


--
-- Name: lab_result lab_result_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_result
    ADD CONSTRAINT lab_result_pkey PRIMARY KEY (lab_result_id);


--
-- Name: medication medication_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medication
    ADD CONSTRAINT medication_pkey PRIMARY KEY (medication_id);


--
-- Name: medication medication_rxnorm_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medication
    ADD CONSTRAINT medication_rxnorm_code_key UNIQUE (rxnorm_code);


--
-- Name: patient patient_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patient
    ADD CONSTRAINT patient_email_key UNIQUE (email);


--
-- Name: patient patient_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patient
    ADD CONSTRAINT patient_pkey PRIMARY KEY (patient_id);


--
-- Name: prescription prescription_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescription
    ADD CONSTRAINT prescription_pkey PRIMARY KEY (prescription_id);


--
-- Name: provider provider_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.provider
    ADD CONSTRAINT provider_email_key UNIQUE (email);


--
-- Name: provider provider_license_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.provider
    ADD CONSTRAINT provider_license_number_key UNIQUE (license_number);


--
-- Name: provider provider_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.provider
    ADD CONSTRAINT provider_pkey PRIMARY KEY (provider_id);


--
-- Name: one_primary_dx_per_encounter; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX one_primary_dx_per_encounter ON public.encounter_diagnosis USING btree (encounter_id) WHERE is_primary;


--
-- Name: access_grant access_grant_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_grant
    ADD CONSTRAINT access_grant_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patient(patient_id) ON DELETE CASCADE;


--
-- Name: access_grant access_grant_provider_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_grant
    ADD CONSTRAINT access_grant_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES public.provider(provider_id) ON DELETE CASCADE;


--
-- Name: allergy allergy_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.allergy
    ADD CONSTRAINT allergy_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patient(patient_id) ON DELETE CASCADE;


--
-- Name: encounter_diagnosis encounter_diagnosis_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.encounter_diagnosis
    ADD CONSTRAINT encounter_diagnosis_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounter(encounter_id) ON DELETE CASCADE;


--
-- Name: encounter_diagnosis encounter_diagnosis_icd_code_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.encounter_diagnosis
    ADD CONSTRAINT encounter_diagnosis_icd_code_fkey FOREIGN KEY (icd_code) REFERENCES public.diagnosis_code(icd_code) ON DELETE RESTRICT;


--
-- Name: encounter encounter_facility_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.encounter
    ADD CONSTRAINT encounter_facility_id_fkey FOREIGN KEY (facility_id) REFERENCES public.facility(facility_id) ON DELETE RESTRICT;


--
-- Name: encounter encounter_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.encounter
    ADD CONSTRAINT encounter_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patient(patient_id) ON DELETE CASCADE;


--
-- Name: encounter encounter_provider_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.encounter
    ADD CONSTRAINT encounter_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES public.provider(provider_id) ON DELETE RESTRICT;


--
-- Name: lab_result lab_result_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_result
    ADD CONSTRAINT lab_result_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounter(encounter_id) ON DELETE CASCADE;


--
-- Name: prescription prescription_encounter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescription
    ADD CONSTRAINT prescription_encounter_id_fkey FOREIGN KEY (encounter_id) REFERENCES public.encounter(encounter_id) ON DELETE CASCADE;


--
-- Name: prescription prescription_medication_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescription
    ADD CONSTRAINT prescription_medication_id_fkey FOREIGN KEY (medication_id) REFERENCES public.medication(medication_id) ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict kNI4kTsvfnoENhzXrCSTURWJCtxGKBinGQBdt2VQEwu2XziXYfdbvqpfTqXuoxE

