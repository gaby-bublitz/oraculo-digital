CREATE TABLE knowledge.sources (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    source_type VARCHAR(30) NOT NULL,
    source_date DATE NOT NULL,
    created_by UUID NOT NULL,
    department_id UUID,
    visibility VARCHAR(20) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT ck_source_type CHECK (
        source_type IN (
            'document', 'whatsapp', 'email', 'experience'
        )
    ),

    CONSTRAINT ck_source_visibility CHECK (
        visibility IN ('internal', 'restricted')
    )
);

CREATE TABLE knowledge.source_versions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id UUID NOT NULL
        REFERENCES knowledge.sources(id),
    version INTEGER NOT NULL CHECK (version > 0),
    object_key TEXT NOT NULL,
    content_hash VARCHAR(64) NOT NULL,
    media_type VARCHAR(150) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'pending',
    is_current BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_source_version
        UNIQUE (source_id, version),

    CONSTRAINT ck_content_hash CHECK (
        content_hash ~ '^[a-fA-F0-9]{64}$'
    ),

    CONSTRAINT ck_media_type CHECK (
        media_type IN (
            'text/plain',
            'application/pdf',
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
        )
    ),

    CONSTRAINT ck_current_version_status CHECK (
        NOT is_current OR status = 'completed'
    )
);

CREATE UNIQUE INDEX uq_source_current_version
    ON knowledge.source_versions(source_id)
    WHERE is_current = TRUE;

CREATE TABLE knowledge.source_acl (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id UUID NOT NULL
        REFERENCES knowledge.sources(id),
    department_id UUID,
    role_id UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT ck_acl_scope CHECK (
        department_id IS NOT NULL
        OR role_id IS NOT NULL
    ),

    CONSTRAINT uq_source_acl
        UNIQUE NULLS NOT DISTINCT (
            source_id, department_id, role_id
        )
);

CREATE INDEX idx_sources_visibility
    ON knowledge.sources(visibility, active);
