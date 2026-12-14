import os

import boto3
import httpx

from botocore.exceptions import BotoCoreError, ClientError
from fastapi import HTTPException
from sqlalchemy.exc import SQLAlchemyError

from app.clients.document_client import (
    get_source_metadata,
    download_document,
    InvalidDocument,
)
from app.clients.java_client import (
    AccessDenied,
    AuthorizationUnavailable,
)
from app.security.service_auth import (
    validate_service_token,
    InvalidServiceToken,
    ServiceAuthenticationUnavailable,
)
from app.providers.factory import get_provider
from app.services.ingestion import ingest_source


def get_engine():
    from app.database import engine
    return engine


def execute_ingestion(source_id, version_id, service_token):

    if os.getenv("RAG_INGEST_ENABLED", "false").lower() != "true":
        raise HTTPException(
            status_code=503,
            detail="Ingestion not available yet",
        )

    try:
        validate_service_token(
            service_token,
            os.getenv("JAVA_RAG_TOKEN"),
        )

    except InvalidServiceToken:
        raise HTTPException(
            status_code=403,
            detail="Access denied",
        ) from None

    except ServiceAuthenticationUnavailable:
        raise HTTPException(
            status_code=503,
            detail="Authentication unavailable",
        ) from None

    java_url = os.getenv("JAVA_BASE_URL")
    java_token = os.getenv("RAG_JAVA_TOKEN")
    bucket = os.getenv("S3_BUCKET_NAME")
    region = os.getenv("AWS_REGION", "us-east-1")

    if not all([java_url, java_token, bucket]):
        raise HTTPException(
            status_code=503,
            detail="Ingestion configuration unavailable",
        )

    try:
        with httpx.Client(trust_env=False) as client:
            metadata = get_source_metadata(
                client,
                java_url,
                java_token,
                source_id,
                version_id,
            )

        s3 = boto3.client("s3", region_name=region)

        try:
            content = download_document(
                s3,
                bucket,
                metadata,
            )
        finally:
            s3.close()

        provider = get_provider()

        return ingest_source(
            get_engine(),
            provider,
            source_id,
            version_id,
            content,
            metadata.media_type,
        )

    except AccessDenied:
        raise HTTPException(
            status_code=403,
            detail="Access denied",
        ) from None

    except (InvalidDocument, ValueError):
        raise HTTPException(
            status_code=400,
            detail="Invalid document",
        ) from None

    except (
        AuthorizationUnavailable,
        SQLAlchemyError,
        BotoCoreError,
        ClientError,
        httpx.HTTPError,
    ):
        raise HTTPException(
            status_code=503,
            detail="Ingestion dependency unavailable",
        ) from None
