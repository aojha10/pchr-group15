from routes import (dashboard, diagnoses, grants, patients, prescriptions, providers, reports,
                    table_forms, table_list, visits)
from routes.registry import ROUTES

def register_routes(app):
    for rule, view, methods in ROUTES:
        app.add_url_rule(rule, endpoint=view.__name__, view_func=view, methods=methods)
