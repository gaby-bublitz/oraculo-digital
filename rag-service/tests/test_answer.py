import json
import pytest

from uuid import uuid4
from unittest.mock import Mock

from app.api.rag import QueryResponse
from app.services.answer import build_answer


def make_source(title, content):
    source = {
        "source_id": uuid4(),
        "source_version_id": uuid4(),
        "type": "document",
        "title": title,
        "date": "2026-12-01",
    }

    chunk = {
        **source,
        "content": content,
        "locator": "p. 1",
    }

    return source, chunk


def make_provider(status, excerpts):
    provider = Mock()

    provider.generate_structured.return_value = json.dumps({
        "status": status,
        "excerpts": excerpts,
    })

    return provider


def test_answered():
    source, chunk = make_source(
        "Manual TI",
        "Solicitar acesso pelo Service Desk.",
    )

    provider = make_provider("answered", [{
        "reference": "F1",
        "quote": chunk["content"],
    }])

    result = QueryResponse.model_validate(
        build_answer(
            provider,
            "Como solicitar acesso?",
            [chunk],
            [source],
        )
    )

    assert result.status == "answered"
    assert len(result.sources) == 1
    assert result.sources[0].title == "Manual TI"
    assert "2026-12-01" in result.answer


def test_no_evidence():
    provider = Mock()

    result = build_answer(
        provider, "Pergunta", [], []
    )

    assert result["status"] == "insufficient_evidence"
    assert result["sources"] == []
    provider.generate_structured.assert_not_called()


def test_unauthorized_evidence():
    source, chunk = make_source(
        "Manual restrito",
        "Conteudo confidencial ficticio.",
    )

    provider = Mock()

    with pytest.raises(ValueError):
        build_answer(
            provider, "Pergunta", [chunk], []
        )

    provider.generate_structured.assert_not_called()


def test_conflict():
    s1, c1 = make_source(
        "Manual TI", "Prazo de 24 horas."
    )

    s2, c2 = make_source(
        "Comunicado", "Prazo de 48 horas."
    )

    provider = make_provider("conflict", [
        {"reference": "F1", "quote": c1["content"]},
        {"reference": "F2", "quote": c2["content"]},
    ])

    result = QueryResponse.model_validate(
        build_answer(
            provider,
            "Qual o prazo?",
            [c1, c2],
            [s1, s2],
        )
    )

    assert result.status == "conflict"
    assert len(result.sources) == 2
    assert len(result.divergences) == 1


def test_invented_reference():
    source, chunk = make_source(
        "Manual TI", "Prazo de 24 horas."
    )

    provider = make_provider("answered", [{
        "reference": "F99",
        "quote": chunk["content"],
    }])

    result = build_answer(
        provider, "Pergunta", [chunk], [source]
    )

    assert result["status"] == "insufficient_evidence"


def test_invented_quote():
    source, chunk = make_source(
        "Manual TI", "Prazo de 24 horas."
    )

    provider = make_provider("answered", [{
        "reference": "F1",
        "quote": "Prazo de 72 horas.",
    }])

    result = build_answer(
        provider, "Pergunta", [chunk], [source]
    )

    assert result["status"] == "insufficient_evidence"


def test_invalid_model_response():
    source, chunk = make_source(
        "Manual TI", "Prazo de 24 horas."
    )

    provider = Mock()
    provider.generate_structured.return_value = "Invalid JSON"

    result = build_answer(
        provider, "Pergunta", [chunk], [source]
    )

    assert result["status"] == "insufficient_evidence"


def test_authorization_unavailable():
    provider = Mock()

    with pytest.raises(ValueError):
        build_answer(
            provider, "Pergunta", [], None
        )

    provider.generate_structured.assert_not_called()
