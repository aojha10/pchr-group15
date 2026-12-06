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

Then open http://localhost:5000