import pytest

from uuid import uuid4
from unittest.mock import Mock, MagicMock, patch

from app.services.retrieval import retrieve_chunks


def test_no_authorized_sources():
    engine = Mock()
    provider = Mock()

    result = retrieve_chunks(
        engine,
        provider,
        "Como acessar homologacao?",
        [],
    )

    assert result == []
    provider.embed.assert_not_called()
    engine.connect.assert_not_called()


def test_authorization_unavailable():
    engine = Mock()
    provider = Mock()

    with pytest.raises(ValueError):
        retrieve_chunks(
            engine,
            provider,
            "Qual o procedimento?",
            None,
        )

    provider.embed.assert_not_called()
    engine.connect.assert_not_called()


def test_empty_question():
    with pytest.raises(ValueError):
        retrieve_chunks(
            Mock(),
            Mock(),
            "",
            [],
        )


def test_invalid_embedding():
    provider = Mock()
    provider.embed.return_value = [0.1] * 384

    with pytest.raises(ValueError):
        retrieve_chunks(
            Mock(),
            provider,
            "Como acessar homologacao?",
            [{
                "source_id": uuid4(),
                "source_version_id": uuid4(),
            }],
        )


def test_authorized_pairs_forwarded():
    source_id = uuid4()
    version_id = uuid4()

    engine = MagicMock()
    provider = Mock()

    provider.embedding_model = "bge-m3:567m"
    provider.embed.return_value = [0.1] * 1024

    allowed = [{
        "source_id": source_id,
        "source_version_id": version_id,
    }]

    with patch(
        "app.services.retrieval.search_authorized_chunks"
    ) as search:

        search.return_value = [{
            "source_id": source_id,
            "source_version_id": version_id,
            "content": "Manual ficticio",
        }]

        result = retrieve_chunks(
            engine,
            provider,
            "Como acessar homologacao?",
            allowed,
        )

        assert len(result) == 1

        assert search.call_args.kwargs[
            "authorized_pairs"
        ] == {(source_id, version_id)}

        assert search.call_args.kwargs[
            "embedding_model"
        ] == "bge-m3:567m"


def test_invalid_retrieval_limit():
    with pytest.raises(ValueError):
        retrieve_chunks(
            Mock(),
            Mock(),
            "Pergunta valida",
            [],
            top_k=100,
        )
