GRANT USAGE ON SCHEMA knowledge TO app_auth;

GRANT SELECT (
    id,
    title,
    source_type,
    source_date,
    visibility,
    active
)
ON knowledge.sources TO app_auth;

GRANT SELECT (
    id,
    source_id,
    is_current,
    status
)
ON knowledge.source_versions TO app_auth;

GRANT SELECT (
    source_id,
    department_id,
    role_id
)
ON knowledge.source_acl TO app_auth;
