import os

import httpx

from fastapi import HTTPException
from sqlalchemy.exc import SQLAlchemyError
from botocore.exceptions import BotoCoreError, ClientError

from app.clients.java_client import (
    get_authorized_sources,
    AccessDenied,
    AuthorizationUnavailable,
)
from app.security.service_auth import (
    validate_service_token,
    InvalidServiceToken,
    ServiceAuthenticationUnavailable,
)
from app.providers.factory import get_provider
from app.services.retrieval import retrieve_chunks
from app.services.answer import build_answer


def get_engine():
    from app.database import engine
    return engine


def execute_query(question, authorization, service_token):

    enabled = os.getenv("RAG_QUERY_ENABLED", "false")

    if enabled.lower() != "true":
        raise HTTPException(
            status_code=503,
            detail="Query not available yet",
        )

    expected_token = os.getenv("CSHARP_RAG_TOKEN")
    java_token = os.getenv("RAG_JAVA_TOKEN")
    java_url = os.getenv("JAVA_BASE_URL")

    try:
        validate_service_token(
            service_token,
            expected_token,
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

    question = question.strip()

    if not question:
        raise HTTPException(
            status_code=400,
            detail="Invalid question",
        )

    if not java_url or not java_token:
        raise HTTPException(
            status_code=503,
            detail="Authorization unavailable",
        )

    try:
        with httpx.Client(trust_env=False) as client:
            sources = get_authorized_sources(
                client,
                java_url,
                authorization,
                java_token,
            )

    except AccessDenied:
        raise HTTPException(
            status_code=403,
            detail="Access denied",
        ) from None

    except AuthorizationUnavailable:
        raise HTTPException(
            status_code=503,
            detail="Authorization unavailable",
        ) from None

    # Sem fontes autorizadas, nao consultar banco ou IA.
    if not sources:
        return build_answer(
            None, question, [], [],
        )

    try:
        provider = get_provider()

        chunks = retrieve_chunks(
            get_engine(),
            provider,
            question,
            sources,
        )

        return build_answer(
            provider,
            question,
            chunks,
            sources,
        )

    except (
        SQLAlchemyError,
        httpx.HTTPError,
        BotoCoreError,
        ClientError,
        ValueError,
    ):
        raise HTTPException(
            status_code=503,
            detail="Knowledge service unavailable",
        ) from None
