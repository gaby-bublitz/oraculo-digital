package com.devs2blu.backend_java.knowledge.rag;

/** Resultado da solicitacao de ingestao. status: pending, processing, completed ou failed. */
public record RagIngestionResult(String status) {

    public static RagIngestionResult pending() {
        return new RagIngestionResult("pending");
    }

    public static RagIngestionResult failed() {
        return new RagIngestionResult("failed");
    }

    public boolean isCompleted() {
        return "completed".equals(status);
    }
}
