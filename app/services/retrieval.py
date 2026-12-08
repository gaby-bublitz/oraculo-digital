import math

from uuid import UUID

from app.repositories.rag_repository import (
    search_authorized_chunks,
)


def retrieve_chunks(
    engine,
    provider,
    question,
    authorized_sources,
    top_k=5,
    min_similarity=0.50,
):
    if not isinstance(question, str):
        raise ValueError("Invalid question")

    question = question.strip()

    if not question or len(question) > 4000:
        raise ValueError("Invalid question")

    if not 1 <= top_k <= 10:
        raise ValueError("Invalid retrieval limit")

    if not 0 <= min_similarity <= 1:
        raise ValueError("Invalid similarity threshold")

    if authorized_sources is None:
        raise ValueError("Authorization unavailable")

    if not authorized_sources:
        return []

    authorized_pairs = {
        (
            UUID(str(source["source_id"])),
            UUID(str(source["source_version_id"])),
        )
        for source in authorized_sources
    }

    query_vector = provider.embed(question)

    if len(query_vector) != 1024:
        raise ValueError("Invalid embedding dimensions")

    if not all(
        math.isfinite(x) for x in query_vector
    ):
        raise ValueError("Invalid embedding values")

    if not any(query_vector):
        raise ValueError("Zero embedding")

    with engine.connect() as conn:
        return search_authorized_chunks(
            conn=conn,
            query_vector=query_vector,
            embedding_model=provider.embedding_model,
            authorized_pairs=authorized_pairs,
            top_k=top_k,
            min_similarity=min_similarity,
        )
