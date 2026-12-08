import math

from app.services.extractor import extract_content
from app.services.chunking import create_chunks
from app.repositories.rag_repository import replace_chunks


MAX_CHUNKS = 200


def prepare_chunks(content, media_type, provider):
    sections = extract_content(content, media_type)
    chunks = create_chunks(sections)

    if not chunks:
        raise ValueError("No chunks generated")

    if len(chunks) > MAX_CHUNKS:
        raise ValueError("Document exceeds chunk limit")

    for chunk in chunks:
        embedding = provider.embed(chunk["content"])

        if len(embedding) != 1024:
            raise ValueError("Invalid embedding dimensions")

        if not all(math.isfinite(x) for x in embedding):
            raise ValueError("Invalid embedding values")

        if not any(embedding):
            raise ValueError("Zero embedding")

        chunk["embedding"] = embedding

    return chunks


def ingest_source(
    engine,
    provider,
    source_id,
    version_id,
    content,
    media_type,
):
    chunks = prepare_chunks(
        content,
        media_type,
        provider,
    )

    with engine.begin() as conn:
        total = replace_chunks(
            conn,
            source_id,
            version_id,
            chunks,
            provider.embedding_model,
        )

    return {
        "source_id": source_id,
        "source_version_id": version_id,
        "status": "completed",
        "chunks_count": total,
    }
