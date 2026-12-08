from uuid import uuid4
from unittest.mock import Mock

import pytest

from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy.exc import SQLAlchemyError

from app.api.rag import router
from app.services import query as service
from app.clients.java_client import (
    AccessDenied,
    AuthorizationUnavailable,
)


HEADERS = {
    "Authorization": "Bearer jwt-ficticio",
    "X-Service-Token": "token-csharp-teste",
}

PAYLOAD = {
    "question": "Como solicitar acesso a homologacao?"
}


@pytest.fixture
def context(monkeypatch):
    monkeypatch.setenv("RAG_QUERY_ENABLED", "true")
    monkeypatch.setenv("JAVA_BASE_URL", "http://java-test")
    monkeypatch.setenv("CSHARP_RAG_TOKEN", "token-csharp-teste")
    monkeypatch.setenv("RAG_JAVA_TOKEN", "token-java-teste")

    sources = [{
        "source_id": str(uuid4()),
        "source_version_id": str(uuid4()),
        "type": "document",
        "title": "Manual ficticio de TI",
        "date": "2026-12-01",
    }]

    authorization = Mock(return_value=sources)
    provider = Mock()
    engine = Mock()
    retrieval = Mock(return_value=[])

    monkeypatch.setattr(
        service, "get_authorized_sources", authorization
    )
    monkeypatch.setattr(
        service, "get_provider", provider
    )
    monkeypatch.setattr(
        service, "get_engine", engine
    )
    monkeypatch.setattr(
        service, "retrieve_chunks", retrieval
    )

    app = FastAPI()
    app.include_router(router)

    with TestClient(app) as client:
        yield {
            "client": client,
            "authorization": authorization,
            "provider": provider,
            "engine": engine,
            "retrieval": retrieval,
            "sources": sources,
        }


def test_query_success(context, monkeypatch):
    answer = {
        "query_id": str(uuid4()),
        "status": "answered",
        "answer": "Solicite pelo Service Desk.",
        "sources": context["sources"],
        "divergences": [],
    }

    builder = Mock(return_value=answer)

    monkeypatch.setattr(
        service, "build_answer", builder
    )

    response = context["client"].post(
        "/internal/rag/query",
        json=PAYLOAD,
        headers=HEADERS,
    )

    assert response.status_code == 200
    assert response.json()["status"] == "answered"

    context["authorization"].assert_called_once()
    context["retrieval"].assert_called_once_with(
        context["engine"].return_value,
        context["provider"].return_value,
        PAYLOAD["question"],
        context["sources"],
    )

    builder.assert_called_once_with(
        context["provider"].return_value,
        PAYLOAD["question"],
        [],
        context["sources"],
    )


def test_invalid_service_token(context):
    response = context["client"].post(
        "/internal/rag/query",
        json=PAYLOAD,
        headers={
            **HEADERS,
            "X-Service-Token": "invalido",
        },
    )

    assert response.status_code == 403
    context["authorization"].assert_not_called()
    context["provider"].assert_not_called()
    context["engine"].assert_not_called()


def test_java_denied(context):
    context["authorization"].side_effect = AccessDenied()

    response = context["client"].post(
        "/internal/rag/query",
        json=PAYLOAD,
        headers=HEADERS,
    )

    assert response.status_code == 403
    context["provider"].assert_not_called()
    context["engine"].assert_not_called()


def test_java_unavailable(context):
    context["authorization"].side_effect = (
        AuthorizationUnavailable()
    )

    response = context["client"].post(
        "/internal/rag/query",
        json=PAYLOAD,
        headers=HEADERS,
    )

    assert response.status_code == 503
    context["provider"].assert_not_called()
    context["engine"].assert_not_called()


def test_no_authorized_sources(context):
    context["authorization"].return_value = []

    response = context["client"].post(
        "/internal/rag/query",
        json=PAYLOAD,
        headers=HEADERS,
    )

    assert response.status_code == 200
    assert response.json()["status"] == (
        "insufficient_evidence"
    )
    assert response.json()["sources"] == []

    context["provider"].assert_not_called()
    context["engine"].assert_not_called()
    context["retrieval"].assert_not_called()


def test_database_unavailable(context):
    context["retrieval"].side_effect = (
        SQLAlchemyError("Simulated database failure")
    )

    response = context["client"].post(
        "/internal/rag/query",
        json=PAYLOAD,
        headers=HEADERS,
    )

    assert response.status_code == 503


def test_query_disabled(context, monkeypatch):
    monkeypatch.setenv("RAG_QUERY_ENABLED", "false")

    response = context["client"].post(
        "/internal/rag/query",
        json=PAYLOAD,
        headers=HEADERS,
    )

    assert response.status_code == 503
    context["authorization"].assert_not_called()


def test_missing_configuration(context, monkeypatch):
    monkeypatch.delenv("RAG_JAVA_TOKEN", raising=False)

    response = context["client"].post(
        "/internal/rag/query",
        json=PAYLOAD,
        headers=HEADERS,
    )

    assert response.status_code == 503
    context["authorization"].assert_not_called()
    context["provider"].assert_not_called()


def test_blank_question(context):
    response = context["client"].post(
        "/internal/rag/query",
        json={"question": "   "},
        headers=HEADERS,
    )

    assert response.status_code == 400
    context["authorization"].assert_not_called()
