def friendly_error(exc):
    code = getattr(exc, "pgcode", None)
    diag = getattr(exc, "diag", None)
    constraint = getattr(diag, "constraint_name", None) if diag else None
    detail = getattr(diag, "message_detail", None) if diag else None
    if code == "23505":
        return f"That value already exists (unique constraint {constraint}). {detail or ''}".strip()
    if code == "23503":
        return ("This row is linked to other records, so the database blocked the change "
                f"(foreign key {constraint}). {detail or ''}").strip()
    if code == "23514":
        return f"A value is not allowed by the rule {constraint}."
    if code == "23502":
        return f"A required field is missing ({getattr(diag, 'column_name', '')})."
    if code and code.startswith("22"):
        return "One of the values has the wrong format (check dates and numbers)."
    return str(exc).splitlines()[0]
