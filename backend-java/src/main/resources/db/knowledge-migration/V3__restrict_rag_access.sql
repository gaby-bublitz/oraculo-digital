DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_rag') THEN
        REVOKE SELECT ON
            knowledge.sources,
            knowledge.source_versions,
            knowledge.source_acl
        FROM app_rag;

        REVOKE USAGE ON SCHEMA knowledge FROM app_rag;
    END IF;
END
$$;
