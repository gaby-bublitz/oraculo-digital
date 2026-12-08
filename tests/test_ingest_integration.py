from hashlib import sha256
from io import BytesIO
from uuid import uuid4
from unittest.mock import Mock

import httpx
import pytest

from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.api.rag import router
from app.services import ingest_integration as service
from app.clients.document_client import (
    SourceMetadata,
    download_document,
    get_source_metadata,
    InvalidDocument,
)
from app.clients.java_client import (
    AccessDenied,
    AuthorizationUnavailable,
)


CONTENT = b"Manual ficticio de TI."


@pytest.fixture
def metadata():
    return SourceMetadata(
        source_id=uuid4(),
        source_version_id=uuid4(),
        object_key="documents/manual.txt",
        media_type="text/plain",
        content_hash=sha256(CONTENT).hexdigest(),
    )


def test_download_integrity(metadata):
    s3 = Mock()

    s3.get_object.return_value = {
        "Body": BytesIO(CONTENT),
        "ContentLength": len(CONTENT),
    }

    assert download_document(
        s3, "bucket-teste", metadata
    ) == CONTENT

    s3.get_object.assert_called_once_with(
        Bucket="bucket-teste",
        Key=metadata.object_key,
    )


def test_invalid_hash(metadata):
    s3 = Mock()

    s3.get_object.return_value = {
        "Body": BytesIO(b"Documento alterado"),
        "ContentLength": 18,
    }

    with pytest.raises(InvalidDocument):
        download_document(s3, "bucket-teste", metadata)


def test_file_too_large(metadata):
    s3 = Mock()

    s3.get_object.return_value = {
        "Body": BytesIO(b"test"),
        "ContentLength": 11 * 1024 * 1024,
    }

    with pytest.raises(InvalidDocument):
        download_document(s3, "bucket-teste", metadata)


def test_metadata_success(metadata):
    def handler(request):
        assert request.headers["X-Service-Token"] == "rag-java"

        return httpx.Response(
            200,
            json=metadata.model_dump(mode="json"),
        )

    with httpx.Client(
        transport=httpx.MockTransport(handler)
    ) as client:

        result = get_source_metadata(
            client,
            "http://java-test",
            "rag-java",
            metadata.source_id,
            metadata.source_version_id,
        )

    assert result == metadata


def test_metadata_wrong_version(metadata):
    transport = httpx.MockTransport(
        lambda request: httpx.Response(
            200,
            json=metadata.model_dump(mode="json"),
        )
    )

    with httpx.Client(transport=transport) as client:
        with pytest.raises(AccessDenied):
            get_source_metadata(
                client,
                "http://java-test",
                "rag-java",
                metadata.source_id,
                uuid4(),
            )


@pytest.fixture
def context(monkeypatch, metadata):
    monkeypatch.setenv("RAG_INGEST_ENABLED", "true")
    monkeypatch.setenv("JAVA_RAG_TOKEN", "java-rag")
    monkeypatch.setenv("RAG_JAVA_TOKEN", "rag-java")
    monkeypatch.setenv("JAVA_BASE_URL", "http://java-test")
    monkeypatch.setenv("S3_BUCKET_NAME", "bucket-teste")

    mocks = {
        "get_source_metadata": Mock(return_value=metadata),
        "download_document": Mock(return_value=CONTENT),
        "get_provider": Mock(),
        "get_engine": Mock(),
        "ingest_source": Mock(return_value={
            "source_id": metadata.source_id,
            "source_version_id": metadata.source_version_id,
            "status": "completed",
            "chunks_count": 1,
        }),
    }

    for name, mock in mocks.items():
        monkeypatch.setattr(service, name, mock)

    monkeypatch.setattr(service.boto3, "client", Mock())

    app = FastAPI()
    app.include_router(router)

    with TestClient(app) as client:
        yield client, mocks, {
            "source_id": str(metadata.source_id),
            "source_version_id": str(metadata.source_version_id),
        }


def post_ingest(context, token="java-rag"):
    client, mocks, payload = context

    return client.post(
        "/internal/rag/ingest",
        json=payload,
        headers={"X-Service-Token": token},
    )


def test_ingestion_success(context):
    response = post_ingest(context)

    assert response.status_code == 200
    assert response.json()["status"] == "completed"

    mocks = context[1]

    mocks["get_source_metadata"].assert_called_once()
    mocks["download_document"].assert_called_once()
    mocks["ingest_source"].assert_called_once()


def test_ingestion_invalid_token(context):
    response = post_ingest(context, "invalid")

    assert response.status_code == 403

    context[1]["get_source_metadata"].assert_not_called()
    context[1]["download_document"].assert_not_called()
    context[1]["ingest_source"].assert_not_called()


def test_ingestion_metadata_unavailable(context):
    context[1]["get_source_metadata"].side_effect = (
        AuthorizationUnavailable()
    )

    response = post_ingest(context)

    assert response.status_code == 503

    context[1]["download_document"].assert_not_called()
    context[1]["ingest_source"].assert_not_called()


def test_ingestion_invalid_document(context):
    context[1]["download_document"].side_effect = (
        InvalidDocument()
    )

    response = post_ingest(context)

    assert response.status_code == 400

    context[1]["ingest_source"].assert_not_called()


def test_ingestion_disabled(context, monkeypatch):
    monkeypatch.setenv("RAG_INGEST_ENABLED", "false")

    response = post_ingest(context)

    assert response.status_code == 503

    context[1]["get_source_metadata"].assert_not_called()
