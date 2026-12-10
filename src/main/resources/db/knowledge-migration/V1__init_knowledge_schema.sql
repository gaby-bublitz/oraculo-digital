-- Schema knowledge (dono: app_knowledge). Historico Flyway proprio em knowledge.flyway_schema_history.
-- Relacionamentos com o schema auth sao logicos (sem foreign keys entre dominios).

CREATE TABLE IF NOT EXISTS knowledge.sources (
    id UUID PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    source_type VARCHAR(30) NOT NULL
        CHECK (source_type IN ('document', 'whatsapp', 'email', 'experience')),
    source_date DATE NOT NULL,
    created_by UUID NOT NULL,
    department_id UUID,
    visibility VARCHAR(20) NOT NULL
        CHECK (visibility IN ('internal', 'restricted')),
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS knowledge.source_versions (
    id UUID PRIMARY KEY,
    source_id UUID NOT NULL REFERENCES knowledge.sources(id),
    version INTEGER NOT NULL CHECK (version > 0),
    object_key TEXT NOT NULL,
    content_hash VARCHAR(64) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'processing', 'completed', 'failed')),
    is_current BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_source_version UNIQUE (source_id, version)
);

CREATE TABLE IF NOT EXISTS knowledge.source_acl (
    id UUID PRIMARY KEY,
    source_id UUID NOT NULL REFERENCES knowledge.sources(id),
    department_id UUID,
    role_id UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT ck_source_acl_target CHECK (department_id IS NOT NULL OR role_id IS NOT NULL)
);

-- Apenas uma versao corrente por fonte.
CREATE UNIQUE INDEX IF NOT EXISTS uq_source_versions_current
    ON knowledge.source_versions (source_id) WHERE is_current;

CREATE INDEX IF NOT EXISTS idx_sources_created_by ON knowledge.sources (created_by);
CREATE INDEX IF NOT EXISTS idx_sources_active_visibility ON knowledge.sources (active, visibility);
CREATE INDEX IF NOT EXISTS idx_source_versions_source ON knowledge.source_versions (source_id);
CREATE INDEX IF NOT EXISTS idx_source_acl_source ON knowledge.source_acl (source_id);

-- Leitura para outros dominios: app_auth (query de fontes autorizadas / RBAC) e app_rag (resolucao da fonte).
-- Protegido para ambientes onde os roles ainda nao existem.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_auth') THEN
        GRANT USAGE ON SCHEMA knowledge TO app_auth;
        GRANT SELECT ON knowledge.sources, knowledge.source_versions, knowledge.source_acl TO app_auth;
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_rag') THEN
        GRANT USAGE ON SCHEMA knowledge TO app_rag;
        GRANT SELECT ON knowledge.sources, knowledge.source_versions, knowledge.source_acl TO app_rag;
    END IF;
END
$$;
