"""Create RAG ingestion and vector tables."""

from alembic import op

revision = "001"
down_revision = None
branch_labels = None
depends_on = None


def upgrade():
    op.execute("""
        CREATE TABLE rag.ingestion_jobs (
            id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
            source_id UUID NOT NULL,
            source_version_id UUID NOT NULL UNIQUE,
            status VARCHAR(30) NOT NULL DEFAULT 'pending',
            chunks_count INTEGER NOT NULL DEFAULT 0,
            error_message TEXT,
            started_at TIMESTAMPTZ,
            finished_at TIMESTAMPTZ,
            created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

            CONSTRAINT uq_ingestion_source_version
                UNIQUE (source_id, source_version_id),

            CONSTRAINT ck_ingestion_status
                CHECK (status IN (
                    'pending',
                    'processing',
                    'completed',
                    'failed'
                )),

            CONSTRAINT ck_chunks_count
                CHECK (chunks_count >= 0)
        )
    """)

    op.execute("""
        CREATE TABLE rag.chunks (
            id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
            source_id UUID NOT NULL,
            source_version_id UUID NOT NULL,
            chunk_index INTEGER NOT NULL,
            content TEXT NOT NULL,
            content_hash VARCHAR(64) NOT NULL,
            locator TEXT,
            embedding public.vector(1024) NOT NULL,
            embedding_model VARCHAR(150) NOT NULL,
            created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

            CONSTRAINT fk_chunks_ingestion
                FOREIGN KEY (source_id, source_version_id)
                REFERENCES rag.ingestion_jobs (
                    source_id, source_version_id
                ),

            CONSTRAINT uq_chunk_version_index
                UNIQUE (source_version_id, chunk_index),

            CONSTRAINT ck_chunk_index
                CHECK (chunk_index >= 0),

            CONSTRAINT ck_chunk_content
                CHECK (length(trim(content)) > 0)
        )
    """)

    op.execute("""
        CREATE INDEX ix_chunks_source_version
        ON rag.chunks (source_id, source_version_id)
    """)

    op.execute("""
        CREATE INDEX ix_ingestion_status
        ON rag.ingestion_jobs (status)
    """)

    op.execute("""
        CREATE INDEX ix_chunks_embedding_model
        ON rag.chunks (embedding_model)
    """)


def downgrade():
    op.execute("DROP TABLE rag.chunks")
    op.execute("DROP TABLE rag.ingestion_jobs")
