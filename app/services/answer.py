from typing import Literal
from uuid import UUID, uuid4

from pydantic import BaseModel, Field, ValidationError


class EvidenceQuote(BaseModel):
    reference: str
    quote: str = Field(min_length=1, max_length=800)


class ModelDecision(BaseModel):
    status: Literal[
        "answered",
        "conflict",
        "insufficient_evidence",
    ]
    excerpts: list[EvidenceQuote] = Field(max_length=5)


def source_key(item):
    return (
        UUID(str(item["source_id"])),
        UUID(str(item["source_version_id"])),
    )


def build_answer(
    provider,
    question,
    chunks,
    authorized_sources,
):
    query_id = uuid4()

    def insufficient():
        return {
            "query_id": query_id,
            "status": "insufficient_evidence",
            "answer": (
                "Nao encontrei evidencias suficientes "
                "nas fontes disponiveis para responder."
            ),
            "sources": [],
            "divergences": [],
        }

    if authorized_sources is None:
        raise ValueError("Authorization unavailable")

    metadata = {
        source_key(source): source
        for source in authorized_sources
    }

    if not chunks:
        return insufficient()

    # Defesa adicional antes de enviar dados ao modelo.
    for chunk in chunks:
        if source_key(chunk) not in metadata:
            raise ValueError("Unauthorized evidence")

    evidence = []
    references = {}

    for index, chunk in enumerate(chunks[:5], 1):
        reference = f"F{index}"
        key = source_key(chunk)
        source = metadata[key]

        references[reference] = {
            "source": {
                "source_id": key[0],
                "source_version_id": key[1],
                "type": source["type"],
                "title": source["title"],
                "date": source["date"],
                "locator": chunk.get("locator"),
            },
            "content": chunk["content"],
        }

        evidence.append({
            "reference": reference,
            "title": source["title"],
            "date": str(source["date"]),
            "content": chunk["content"],
        })

    raw = provider.generate_structured(
        question=question,
        evidence=evidence,
        schema=ModelDecision.model_json_schema(),
    )

    try:
        decision = ModelDecision.model_validate_json(raw)
    except ValidationError:
        return insufficient()

    if decision.status == "insufficient_evidence":
        return insufficient()

    if not decision.excerpts:
        return insufficient()

    sources = []
    excerpts = []
    used_references = set()

    for item in decision.excerpts:
        if item.reference not in references:
            return insufficient()

        ref = references[item.reference]
        quote = item.quote.strip()

        # O trecho deve existir literalmente na fonte.
        if not quote or quote not in ref["content"]:
            return insufficient()

        if item.reference in used_references:
            continue

        used_references.add(item.reference)

        source = ref["source"]

        if source not in sources:
            sources.append(source)

        excerpts.append(
            f'{quote} [{source["title"]} - '
            f'{source["date"]}]'
        )

    divergences = []

    if decision.status == "conflict":
        distinct_sources = {
            source["source_id"]
            for source in sources
        }

        if len(distinct_sources) < 2:
            return insufficient()

        description = (
            "Foram identificadas informacoes "
            "divergentes entre as fontes."
        )

        divergences.append({
            "description": description,
            "sources": sources,
        })

        answer = (
            description + "\n\n" +
            "\n\n".join(excerpts)
        )

    else:
        answer = "\n\n".join(excerpts)

    return {
        "query_id": query_id,
        "status": decision.status,
        "answer": answer,
        "sources": sources,
        "divergences": divergences,
    }
