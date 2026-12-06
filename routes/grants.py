from flask import flash, redirect, request, url_for

from db import execute
from routes.registry import route

@route("/grants/<int:gid>/revoke", methods=["POST"])
def grant_revoke(gid):
    n = execute("UPDATE access_grant SET revoked_on = CURRENT_DATE WHERE grant_id = %s AND revoked_on IS NULL", [gid])
    flash(f"Grant #{gid} revoked. It stays in the table as history." if n else "That grant was already revoked.",
          "success" if n else "warning")
    return redirect(request.form.get("next") or url_for("table_list", key="grants"))
