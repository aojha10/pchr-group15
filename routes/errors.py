from flask import render_template

def db_down(exc):
    return render_template("error.html", message="Could not connect to PostgreSQL. Check that the server is running "
                                                 "and that DATABASE_URL points at the pchr database.",
                           detail=str(exc)), 500
