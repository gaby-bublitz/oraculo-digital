from hashlib import sha256
from contextlib import closing
from typing import Literal
from uuid import UUID

import httpx
from pydantic import BaseModel, Field, ValidationError

from app.services.extractor import MAX_FILE_SIZE
from app.clients.java_client import (
    AccessDenied,
    AuthorizationUnavailable,
)


class InvalidDocument(ValueError):
    pass


class SourceMetadata(BaseModel):
    source_id: UUID
    source_version_id: UUID
    object_key: str = Field(min_length=1, max_length=1024)
    content_hash: str = Field(pattern=r"^[a-fA-F0-9]{64}$")

    media_type: Literal[
        "text/plain",
        "application/pdf",
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
    ]


def get_source_metadata(
    client,
    base_url,
    service_token,
    source_id,
    version_id,
):
    url = (
        f"{base_url.rstrip('/')}/internal/sources/"
        f"{source_id}/versions/{version_id}"
    )

    try:
        response = client.get(
            url,
            headers={"X-Service-Token": service_token},
            timeout=10,
            follow_redirects=False,
        )

    except httpx.RequestError:
        raise AuthorizationUnavailable(
            "Metadata service unavailable"
        ) from None

    if response.status_code in (403, 404):
        raise AccessDenied("Source unavailable")

    if response.status_code != 200:
        raise AuthorizationUnavailable(
            "Metadata service unavailable"
        )

    try:
        metadata = SourceMetadata.model_validate(
            response.json()
        )

    except (ValueError, ValidationError):
        raise AuthorizationUnavailable(
            "Invalid source metadata"
        ) from None

    if (
        metadata.source_id != source_id
        or metadata.source_version_id != version_id
    ):
        raise AccessDenied("Invalid source version")

    return metadata


def download_document(s3, bucket, metadata):
    response = s3.get_object(
        Bucket=bucket,
        Key=metadata.object_key,
    )

    with closing(response["Body"]) as body:

        if response["ContentLength"] > MAX_FILE_SIZE:
            raise InvalidDocument("File too large")

        content = body.read(MAX_FILE_SIZE + 1)

    if not content or len(content) > MAX_FILE_SIZE:
        raise InvalidDocument("Invalid file size")

    actual_hash = sha256(content).hexdigest()

    if actual_hash != metadata.content_hash.lower():
        raise InvalidDocument("Document integrity failure")

    return content
