from uuid import uuid4

import httpx
import pytest

from app.clients.java_client import (
    get_authorized_sources,
    AccessDenied,
    AuthorizationUnavailable,
)


def execute(status, payload):
    def handler(request):
        assert request.headers["Authorization"] == (
            "Bearer token-ficticio"
        )

        assert request.headers["X-Service-Token"] == (
            "service-token-ficticio"
        )

        assert request.url.path == (
            "/internal/access/sources"
        )

        return httpx.Response(
            status,
            json=payload,
        )

    transport = httpx.MockTransport(handler)

    with httpx.Client(transport=transport) as client:
        return get_authorized_sources(
            client,
            "http://java-test",
            "Bearer token-ficticio",
            "service-token-ficticio",
        )


def test_authorized_sources():
    source = {
        "source_id": str(uuid4()),
        "source_version_id": str(uuid4()),
        "type": "document",
        "title": "Manual ficticio",
        "date": "2026-12-01",
    }

    assert execute(200, [source]) == [source]


def test_no_sources():
    assert execute(200, []) == []


@pytest.mark.parametrize("status", [401, 403])
def test_access_denied(status):
    with pytest.raises(AccessDenied):
        execute(status, {})


@pytest.mark.parametrize("status", [500, 503, 302])
def test_service_unavailable(status):
    with pytest.raises(AuthorizationUnavailable):
        execute(status, {})


def test_invalid_metadata():
    with pytest.raises(AuthorizationUnavailable):
        execute(200, [{"title": "Documento"}])


def test_missing_token():
    with httpx.Client() as client:
        with pytest.raises(AccessDenied):
            get_authorized_sources(
                client,
                "http://java-test",
                "",
                "service-token-ficticio",
            )


def test_connection_failure():
    def handler(request):
        raise httpx.ConnectError(
            "Connection refused",
            request=request,
        )

    transport = httpx.MockTransport(handler)

    with httpx.Client(transport=transport) as client:
        with pytest.raises(AuthorizationUnavailable):
            get_authorized_sources(
                client,
                "http://java-test",
                "Bearer token-ficticio",
                "service-token-ficticio",
            )
