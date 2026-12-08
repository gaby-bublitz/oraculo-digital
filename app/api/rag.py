from uuid import UUID
from datetime import date
from typing import Literal

from fastapi import APIRouter, Header, HTTPException
from pydantic import BaseModel, Field

router = APIRouter(
    prefix="/internal/rag",
    tags=["RAG - Internal API"],
)


class IngestRequest(BaseModel):
    source_id: UUID
    source_version_id: UUID


class IngestResponse(BaseModel):
    source_id: UUID
    source_version_id: UUID
    status: Literal["completed"]
    chunks_count: int = Field(ge=0)


class QueryRequest(BaseModel):
    question: str = Field(min_length=1, max_length=4000)


class SourceReference(BaseModel):
    source_id: UUID
    source_version_id: UUID
    type: Literal["document", "whatsapp", "email", "experience"]
    title: str
    date: date
    locator: str | None = None


class Divergence(BaseModel):
    description: str
    sources: list[SourceReference]


class QueryResponse(BaseModel):
    query_id: UUID
    status: Literal[
        "answered",
        "conflict",
        "insufficient_evidence",
    ]
    answer: str
    sources: list[SourceReference]
    divergences: list[Divergence]


@router.post(
    "/ingest",
    response_model=IngestResponse,
    responses={503: {"description": "Service not ready"}},
)
def ingest(
    request: IngestRequest,
    service_token: str = Header(..., alias="X-Service-Token"),
):
    # Authorization and ingestion are not implemented yet.
    raise HTTPException(
        status_code=503,
        detail="Ingestion not available yet",
    )


@router.post(
    "/query",
    response_model=QueryResponse,
    responses={503: {"description": "Service not ready"}},
)
def query(
    request: QueryRequest,
    authorization: str = Header(..., alias="Authorization"),
    service_token: str = Header(..., alias="X-Service-Token"),
):
    # Never retrieve content before validating authorization.
    raise HTTPException(
        status_code=503,
        detail="Query not available yet",
    )
