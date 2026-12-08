from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "UP"


def test_readiness():
    from unittest.mock import patch

    with patch("app.main.engine.connect") as connect:
        connection = connect.return_value.__enter__.return_value

        response = client.get("/ready")

        assert response.status_code == 200
        assert response.json() == {
            "status": "READY",
            "database": "UP",
        }

        statements = [
            str(call.args[0])
            for call in connection.execute.call_args_list
        ]

        assert statements == [
            "SELECT 1",
            "SELECT 1 FROM rag.chunks LIMIT 1",
            "SELECT 1 FROM rag.ingestion_jobs LIMIT 1",
        ]


def test_readiness_database_unavailable():
    from unittest.mock import patch
    from sqlalchemy.exc import SQLAlchemyError

    with patch("app.main.engine.connect") as connect:
        connect.side_effect = SQLAlchemyError(
            "Database unavailable"
        )

        response = client.get("/ready")

        assert response.status_code == 503
        assert response.json()["detail"] == (
            "Database unavailable or not initialized"
        )


def test_readiness_missing_table():
    from unittest.mock import patch
    from sqlalchemy.exc import SQLAlchemyError

    with patch("app.main.engine.connect") as connect:
        connection = connect.return_value.__enter__.return_value

        connection.execute.side_effect = [
            None,
            SQLAlchemyError("Table not found"),
        ]

        response = client.get("/ready")

        assert response.status_code == 503
        assert response.json()["detail"] == (
            "Database unavailable or not initialized"
        )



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
