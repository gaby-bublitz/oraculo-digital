import json

from sqlalchemy import text


def replace_chunks(
    conn,
    source_id,
    version_id,
    chunks,
    embedding_model,
):
    job_id = conn.execute(text("""
        INSERT INTO rag.ingestion_jobs AS j (
            source_id,
            source_version_id,
            status,
            started_at
        )
        VALUES (
            :source_id,
            :version_id,
            'processing',
            now()
        )
        ON CONFLICT (source_version_id)
        DO UPDATE SET
            status = 'processing',
            started_at = now(),
            finished_at = NULL,
            error_message = NULL
        WHERE j.source_id = EXCLUDED.source_id
        RETURNING id
    """), {
        "source_id": source_id,
        "version_id": version_id,
    }).scalar_one_or_none()

    if job_id is None:
        raise ValueError("Source version mismatch")

    conn.execute(text("""
        DELETE FROM rag.chunks
        WHERE source_id = :source_id
          AND source_version_id = :version_id
    """), {
        "source_id": source_id,
        "version_id": version_id,
    })

    records = [{
        "source_id": source_id,
        "version_id": version_id,
        "chunk_index": chunk["chunk_index"],
        "content": chunk["content"],
        "content_hash": chunk["content_hash"],
        "locator": chunk["locator"],
        "embedding": json.dumps(
            chunk["embedding"],
            allow_nan=False,
        ),
        "model": embedding_model,
    } for chunk in chunks]

    if not records:
        raise ValueError("No chunks to persist")

    conn.execute(text("""
        INSERT INTO rag.chunks (
            source_id,
            source_version_id,
            chunk_index,
            content,
            content_hash,
            locator,
            embedding,
            embedding_model
        )
        VALUES (
            :source_id,
            :version_id,
            :chunk_index,
            :content,
            :content_hash,
            :locator,
            CAST(:embedding AS public.vector),
            :model
        )
    """), records)

    conn.execute(text("""
        UPDATE rag.ingestion_jobs
        SET status = 'completed',
            chunks_count = :total,
            finished_at = now()
        WHERE id = :job_id
    """), {
        "job_id": job_id,
        "total": len(records),
    })

    return len(records)


def search_authorized_chunks(
    conn,
    query_vector,
    embedding_model,
    authorized_pairs,
    top_k=5,
    min_similarity=0.50,
):
    if not authorized_pairs:
        return []

    allowed = [
        {
            "source_id": str(source_id),
            "version_id": str(version_id),
        }
        for source_id, version_id in authorized_pairs
    ]

    result = conn.execute(text("""
        WITH allowed AS (
            SELECT DISTINCT source_id, version_id
            FROM jsonb_to_recordset(
                CAST(:allowed AS jsonb)
            ) AS a(
                source_id uuid,
                version_id uuid
            )
        ),
        eligible AS MATERIALIZED (
            SELECT
                c.id AS chunk_id,
                c.source_id,
                c.source_version_id,
                c.chunk_index,
                c.content,
                c.locator,
                c.embedding
            FROM rag.chunks c
            JOIN allowed a
              ON a.source_id = c.source_id
             AND a.version_id = c.source_version_id
            JOIN rag.ingestion_jobs j
              ON j.source_id = c.source_id
             AND j.source_version_id = c.source_version_id
            WHERE c.embedding_model = :model
              AND j.status = 'completed'
        ),
        scored AS (
            SELECT
                chunk_id,
                source_id,
                source_version_id,
                chunk_index,
                content,
                locator,
                1 - (
                    embedding <=>
                    CAST(:query_vector AS public.vector)
                ) AS similarity
            FROM eligible
        )
        SELECT *
        FROM scored
        WHERE similarity >= :min_similarity
        ORDER BY similarity DESC, chunk_id
        LIMIT :top_k
    """), {
        "allowed": json.dumps(allowed),
        "query_vector": json.dumps(
            query_vector,
            allow_nan=False,
        ),
        "model": embedding_model,
        "min_similarity": min_similarity,
        "top_k": top_k,
    })

    return [
        dict(row)
        for row in result.mappings().all()
    ]
