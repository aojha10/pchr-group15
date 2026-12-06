GRANT_STATUS_SQL = """CASE
        WHEN ag.revoked_on IS NOT NULL THEN 'Revoked'
        WHEN CURRENT_DATE < ag.granted_on THEN 'Pending'
        WHEN CURRENT_DATE > ag.expires_on THEN 'Expired'
        ELSE 'Active' END"""
