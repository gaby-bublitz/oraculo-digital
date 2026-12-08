import pytest

from app.services.extractor import extract_content
from app.services.chunking import create_chunks


def test_extract_text():
    sections = extract_content(
        "Manual fictício de TI".encode("utf-8"),
        "text/plain",
    )

    assert len(sections) == 1
    assert sections[0]["content"] == "Manual fictício de TI"


def test_empty_content():
    with pytest.raises(ValueError):
        extract_content(b"", "text/plain")


def test_unsupported_type():
    with pytest.raises(ValueError):
        extract_content(b"test", "application/octet-stream")


def test_chunking():
    sections = [{
        "content": "Procedimento de homologação. " * 100,
        "locator": "p. 1",
    }]

    chunks = create_chunks(sections)

    assert len(chunks) > 1
    assert all(len(c["content"]) <= 800 for c in chunks)
    assert all(len(c["content_hash"]) == 64 for c in chunks)
    assert all(c["locator"] == "p. 1" for c in chunks)


def test_chunk_indices():
    chunks = create_chunks([{
        "content": "Conhecimento fictício. " * 100,
        "locator": "Texto",
    }])

    assert [c["chunk_index"] for c in chunks] == list(
        range(len(chunks))
    )


def test_invalid_overlap():
    with pytest.raises(ValueError):
        create_chunks([], chunk_size=100, overlap=100)
