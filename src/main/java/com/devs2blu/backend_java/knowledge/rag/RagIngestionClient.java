package com.devs2blu.backend_java.knowledge.rag;

import java.time.Duration;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

/**
 * Solicita ao servico RAG a ingestao de uma versao de fonte (POST /internal/rag/ingest).
 * Desabilitado por padrao (RAG_INGESTION_ENABLED=false): a versao fica pending ate a integracao ser validada.
 * Nunca registra token nem conteudo nos logs.
 */
@Component
public class RagIngestionClient {

    private static final Logger log = LoggerFactory.getLogger(RagIngestionClient.class);
    private static final Set<String> KNOWN_STATUS = Set.of("pending", "processing", "completed", "failed");

    private final RestClient client;
    private final boolean enabled;
    private final String serviceToken;

    public RagIngestionClient(
        @Value("${services.rag.base-url}") String baseUrl,
        @Value("${services.rag.ingestion-enabled:false}") boolean enabled,
        @Value("${services.rag.timeout-seconds:120}") long timeoutSeconds,
        @Value("${security.internal.java-rag-token:}") String serviceToken
    ) {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(Duration.ofSeconds(5));
        factory.setReadTimeout(Duration.ofSeconds(timeoutSeconds));
        this.client = RestClient.builder().baseUrl(baseUrl).requestFactory(factory).build();
        this.enabled = enabled;
        this.serviceToken = serviceToken;
    }

    public RagIngestionResult ingest(UUID sourceId, UUID sourceVersionId, int version, String sourceType, String objectKey, String contentHash) {
        if (!enabled) {
            return RagIngestionResult.pending();
        }
        try {
            Map<?, ?> body = client.post()
                .uri("/internal/rag/ingest")
                .header("X-Service-Token", serviceToken)
                .contentType(MediaType.APPLICATION_JSON)
                .body(Map.of(
                    "source_id", sourceId.toString(),
                    "source_version_id", sourceVersionId.toString(),
                    "version", version,
                    "source_type", sourceType,
                    "object_key", objectKey,
                    "content_hash", contentHash
                ))
                .retrieve()
                .body(Map.class);

            Object status = body == null ? null : body.get("status");
            if (status instanceof String s && KNOWN_STATUS.contains(s)) {
                return new RagIngestionResult(s);
            }
            return RagIngestionResult.failed();
        } catch (RuntimeException ex) {
            // Falha fechada: sem detalhes sensiveis no log.
            log.warn("Falha ao solicitar ingestao ao RAG para a versao {}: {}", sourceVersionId, ex.getClass().getSimpleName());
            return RagIngestionResult.failed();
        }
    }
}
