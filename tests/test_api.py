from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "UP"


def test_readiness():
    response = client.get("/ready")
    assert response.status_code == 200
    assert response.json()["database"] == "UP"


def test_openapi():
    response = client.get("/openapi.json")
    assert response.status_code == 200

    paths = response.json()["paths"]

    assert "/health" in paths
    assert "/ready" in paths
    assert "/internal/rag/ingest" in paths
    assert "/internal/rag/query" in paths


def test_query_unavailable():
    response = client.post(
        "/internal/rag/query",
        headers={
            "Authorization": "Bearer test-token",
            "X-Service-Token": "test-token",
        },
        json={"question": "Como solicitar acesso?"},
    )
    assert response.status_code == 503


def test_query_missing_headers():
    response = client.post(
        "/internal/rag/query",
        json={"question": "Como solicitar acesso?"},
    )
    assert response.status_code == 422


def test_ingestion_unavailable():
    response = client.post(
        "/internal/rag/ingest",
        headers={"X-Service-Token": "test-token"},
        json={
            "source_id": "00000000-0000-4000-8000-000000000001",
            "source_version_id": "00000000-0000-4000-8000-000000000002",
        },
    )
    assert response.status_code == 503
