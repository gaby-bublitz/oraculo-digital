from datetime import date as Date
from typing import Literal
from uuid import UUID

import httpx

from pydantic import (
    BaseModel,
    TypeAdapter,
    ValidationError,
)


class AuthorizationUnavailable(Exception):
    pass


class AccessDenied(Exception):
    pass


class AuthorizedSource(BaseModel):
    source_id: UUID
    source_version_id: UUID

    type: Literal[
        "document",
        "email",
        "whatsapp",
        "experience",
    ]

    title: str
    date: Date


def get_authorized_sources(
    client: httpx.Client,
    base_url: str,
    authorization: str,
    service_token: str,
):
    if not authorization.startswith("Bearer "):
        raise AccessDenied("Invalid authorization")

    if not authorization[7:].strip():
        raise AccessDenied("Missing user token")

    if not service_token:
        raise AuthorizationUnavailable(
            "Internal authentication unavailable"
        )

    try:
        response = client.get(
            f"{base_url.rstrip('/')}/internal/access/sources",
            headers={
                "Authorization": authorization,
                "X-Service-Token": service_token,
            },
            timeout=10,
            follow_redirects=False,
        )

    except httpx.RequestError:
        raise AuthorizationUnavailable(
            "Authorization service unavailable"
        ) from None

    if response.status_code in (401, 403):
        raise AccessDenied("Access denied")

    if response.status_code != 200:
        raise AuthorizationUnavailable(
            "Invalid authorization service response"
        )

    try:
        sources = TypeAdapter(
            list[AuthorizedSource]
        ).validate_python(response.json())

    except (ValueError, ValidationError):
        raise AuthorizationUnavailable(
            "Invalid authorized sources"
        ) from None

    return [
        source.model_dump(mode="json")
        for source in sources
    ]
