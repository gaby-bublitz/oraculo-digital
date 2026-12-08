import pytest

from app.services.ingestion import prepare_chunks


class FakeProvider:
    embedding_model = "test-model"

    def embed(self, text):
        return [0.1] * 1024


def test_prepare_chunks():
    chunks = prepare_chunks(
        b"Manual ficticio de homologacao.",
        "text/plain",
        FakeProvider(),
    )

    assert len(chunks) == 1
    assert len(chunks[0]["embedding"]) == 1024
    assert len(chunks[0]["content_hash"]) == 64


def test_invalid_dimensions():
    class InvalidProvider:
        def embed(self, text):
            return [0.1] * 384

    with pytest.raises(ValueError):
        prepare_chunks(
            b"Documento ficticio",
            "text/plain",
            InvalidProvider(),
        )


def test_zero_embedding():
    class ZeroProvider:
        def embed(self, text):
            return [0.0] * 1024

    with pytest.raises(ValueError):
        prepare_chunks(
            b"Documento ficticio",
            "text/plain",
            ZeroProvider(),
        )


def test_empty_document():
    with pytest.raises(ValueError):
        prepare_chunks(
            b"",
            "text/plain",
            FakeProvider(),
        )
