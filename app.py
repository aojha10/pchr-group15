import datetime as dt
import os

import psycopg2
from flask import Flask

from db import close_db
from routes import register_routes
from routes.errors import db_down
from tables import NAV, TABLES

app = Flask(__name__)
app.secret_key = os.environ.get("SECRET_KEY", "pchr-dev-secret")
app.teardown_appcontext(close_db)
app.register_error_handler(psycopg2.OperationalError, db_down)
register_routes(app)

@app.context_processor
def inject_nav():
    return dict(NAV=NAV, TABLES=TABLES, today=dt.date.today())

if __name__ == "__main__":
    app.run(debug=True, port=int(os.environ.get("PORT", 5000)))
