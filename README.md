# PCHR - Patient Controlled Health Record System

CSE 412 Database Management, Fall 2026, Group 15
Abhinav Ojha, Nathan Andrews, Nolan McDonald, Yuvraaj Gupta

A web app for managing health records. Patients decide which providers can see
their records, and the app tracks visits, diagnoses, prescriptions, lab results
and allergies. Built with Flask and PostgreSQL.

## How to run

You need PostgreSQL and Python 3.10 or newer.

**1. Set up the database**

```bash
createdb pchr
psql -d pchr -f database/01_schema.sql
psql -d pchr -f database/02_load_data.sql
```

**2. Install the packages**

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

**3. Start the app**

```bash
python app.py
```

Then open http://127.0.0.1:5000

The app connects to a local database called `pchr`. If yours needs a username
and password, set it first:

```bash
export DATABASE_URL="postgresql://USER:PASSWORD@localhost:5432/pchr"
```

To reset the data, run the two `psql` commands from step 1 again.

## What's in each folder

| Folder | What it does |
|---|---|
| `app.py` | Starts the app |
| `routes/` | The pages, one file per area (patients, visits, reports, ...) |
| `tables/` | Settings for each database table, one file per table |
| `helpers/` | Shared code for forms, saving records and the allergy check |
| `db/` | Connecting to PostgreSQL and showing clear error messages |
| `templates/` | The HTML pages |
| `static/` | CSS and Bootstrap |
| `database/` | SQL to create the tables, load sample data and run example queries |

## What you can do

- Add, view, search, edit and delete records in every table
- See a patient's full history and filter it by provider, date or diagnosis
- Record a visit, which only works if the patient has given that provider access
- Give or take away a provider's access
- Get a warning when a prescription matches a patient's allergy
- See reports on visits, diagnoses and medications
