import json

from io import BytesIO
from unittest.mock import Mock, patch

import pytest

from app.providers.bedrock import BedrockProvider


@pytest.fixture
def provider():
    with patch("app.providers.bedrock.boto3.Session") as session:
        instance = BedrockProvider()
        yield instance


def test_embedding_dimensions(provider):
    vector = [0.1] * 1024

    provider.client.invoke_model.return_value = {
        "body": BytesIO(json.dumps({
            "embedding": vector
        }).encode())
    }

    result = provider.embed("Manual ficticio de TI")

    assert len(result) == 1024

    request = provider.client.invoke_model.call_args.kwargs
    body = json.loads(request["body"])

    assert body["dimensions"] == 1024
    assert body["normalize"] is True


def test_invalid_embedding(provider):
    provider.client.invoke_model.return_value = {
        "body": BytesIO(json.dumps({
            "embedding": [0.1, 0.2]
        }).encode())
    }

    with pytest.raises(ValueError):
        provider.embed("Documento ficticio")


def test_structured_answer(provider):
    expected = {
        "status": "answered",
        "excerpts": [{
            "reference": "F1",
            "quote": "Solicite pelo Service Desk."
        }]
    }

    provider.client.converse.return_value = {
        "stopReason": "end_turn",
        "output": {
            "message": {
                "content": [{
                    "text": json.dumps(expected)
                }]
            }
        }
    }

    result = provider.generate_structured(
        "Como solicitar acesso?",
        [{
            "reference": "F1",
            "content": "Solicite pelo Service Desk."
        }],
        {"type": "object"},
    )

    assert json.loads(result) == expected

    request = provider.client.converse.call_args.kwargs

    assert request["modelId"] == provider.generation_model


@pytest.mark.parametrize("reason", [
    "max_tokens",
    "content_filtered",
    "guardrail_intervened",
])
def test_interrupted_response(provider, reason):
    provider.client.converse.return_value = {
        "stopReason": reason
    }

    with pytest.raises(ValueError):
        provider.generate_structured(
            "Pergunta", [], {}
        )


def test_empty_response(provider):
    provider.client.converse.return_value = {
        "stopReason": "end_turn",
        "output": {
            "message": {"content": []}
        }
    }

    with pytest.raises(ValueError):
        provider.generate_structured(
            "Pergunta", [], {}
        )
