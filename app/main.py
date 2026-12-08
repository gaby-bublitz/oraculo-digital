from fastapi import FastAPI, HTTPException
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError

from app.database import engine

app = FastAPI(
    title="Oraculo Digital - RAG Service",
    description="Servico de conhecimento corporativo e IA",
    version="0.1.0",
)


@app.get("/health")
def health():
    return {
        "status": "UP",
        "service": "rag-service",
        "version": "0.1.0",
    }


@app.get("/ready")
def readiness():
    try:
        with engine.connect() as connection:
            connection.execute(text("SELECT 1"))
            connection.execute(
                text("SELECT 1 FROM rag.chunks LIMIT 1")
            )
            connection.execute(
                text("SELECT 1 FROM rag.ingestion_jobs LIMIT 1")
            )
    except SQLAlchemyError:
        raise HTTPException(
            status_code=503,
            detail="Database unavailable or not initialized",
        )

    return {
        "status": "READY",
        "database": "UP",
    }


from app.api.rag import router as rag_router

app.include_router(rag_router)
