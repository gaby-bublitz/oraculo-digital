package com.devs2blu.backend_java.knowledge.service;

import com.devs2blu.backend_java.auth.dto.response.AuthorizedSourceResponse;
import com.devs2blu.backend_java.auth.service.InternalAccessService;
import com.devs2blu.backend_java.knowledge.domain.NewSource;
import com.devs2blu.backend_java.knowledge.domain.SourceRecord;
import com.devs2blu.backend_java.knowledge.domain.SourceVersionRecord;
import com.devs2blu.backend_java.knowledge.domain.SourceView;
import com.devs2blu.backend_java.knowledge.dto.SourceResponse;
import com.devs2blu.backend_java.knowledge.rag.RagIngestionClient;
import com.devs2blu.backend_java.knowledge.rag.RagIngestionResult;
import com.devs2blu.backend_java.knowledge.repository.KnowledgeRepository;
import com.devs2blu.backend_java.knowledge.storage.ObjectStorage;
import com.devs2blu.backend_java.knowledge.storage.StorageUnavailableException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

@Service
public class SourceService {

    public static final String TYPE_EXPERIENCE = "experience";
    private static final Set<String> VISIBILITIES = Set.of("internal", "restricted");
    private static final Map<String, Set<String>> ALLOWED_EXTENSIONS = Map.of(
        "document", Set.of("pdf", "txt", "md", "docx"),
        "whatsapp", Set.of("txt"),
        "email", Set.of("eml", "txt")
    );

    private final KnowledgeRepository repository;
    private final ObjectStorage storage;
    private final RagIngestionClient rag;
    private final InternalAccessService accessService;
    private final long maxBytes;

    public SourceService(
        KnowledgeRepository repository,
        ObjectStorage storage,
        RagIngestionClient rag,
        InternalAccessService accessService,
        @Value("${knowledge.upload.max-bytes:10485760}") long maxBytes
    ) {
        this.repository = repository;
        this.storage = storage;
        this.rag = rag;
        this.accessService = accessService;
        this.maxBytes = maxBytes;
    }

    /** Importa documento, conversa de WhatsApp ou e-mail (fictiticios no MVP). */
    public SourceResponse upload(UUID userId, NewSource meta, String filename, byte[] content) {
        String type = meta.type() == null ? "" : meta.type().toLowerCase(Locale.ROOT);
        Set<String> extensions = ALLOWED_EXTENSIONS.get(type);
        if (extensions == null) {
            throw new IllegalArgumentException("Tipo de fonte invalido. Use document, whatsapp ou email.");
        }
        String safeName = sanitizeFilename(filename);
        String extension = extensionOf(safeName);
        if (!extensions.contains(extension)) {
            throw new IllegalArgumentException("Extensao nao permitida para " + type + ": " + extensions);
        }
        if (content == null || content.length == 0) {
            throw new IllegalArgumentException("Arquivo vazio.");
        }
        return register(userId, withType(meta, type), safeName, content, contentTypeFor(extension));
    }

    /** Registra experiencia profissional como fonte do tipo experience. */
    public SourceResponse registerExperience(UUID userId, NewSource meta, String text) {
        if (text == null || text.isBlank()) {
            throw new IllegalArgumentException("Conteudo obrigatorio.");
        }
        return register(userId, withType(meta, TYPE_EXPERIENCE), "experience.txt",
            text.getBytes(StandardCharsets.UTF_8), "text/plain; charset=utf-8");
    }

    /** Nova solicitacao de ingestao para a versao mais recente (ex.: apos falha ou RAG desabilitado). */
    public SourceResponse reindex(UUID userId, boolean admin, UUID sourceId) {
        SourceRecord source = requireManageable(userId, admin, sourceId);
        SourceVersionRecord version = repository.findLatestVersion(sourceId)
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        return requestIngestion(source, version);
    }

    public void deactivate(UUID userId, boolean admin, UUID sourceId) {
        requireManageable(userId, admin, sourceId);
        repository.deactivate(sourceId);
    }

    /** Fontes do proprio usuario (qualquer status) e as autorizadas pelo RBAC; admin ve todas. */
    public List<SourceResponse> list(UUID userId, boolean admin) {
        if (admin) {
            return repository.findAllViews().stream().map(SourceResponse::from).toList();
        }
        Map<UUID, SourceView> merged = new LinkedHashMap<>();
        repository.findViewsByCreator(userId).stream()
            .filter(SourceView::active)
            .forEach(v -> merged.put(v.sourceId(), v));

        Set<UUID> authorizedIds = new HashSet<>();
        for (AuthorizedSourceResponse a : accessService.listAuthorizedSources(userId)) {
            authorizedIds.add(a.sourceId());
        }
        repository.findViewsByIds(authorizedIds).forEach(v -> merged.putIfAbsent(v.sourceId(), v));
        return merged.values().stream().map(SourceResponse::from).toList();
    }

    // ---- internos ----

    private SourceResponse register(UUID userId, NewSource meta, String filename, byte[] content, String contentType) {
        validateMeta(meta, content.length);

        UUID sourceId = UUID.randomUUID();
        UUID versionId = UUID.randomUUID();
        String objectKey = "sources/%s/v1/%s".formatted(sourceId, filename);
        String hash = sha256(content);

        try {
            storage.put(objectKey, content, contentType);
        } catch (StorageUnavailableException ex) {
            throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE, "Armazenamento indisponivel.");
        }

        SourceRecord source = new SourceRecord(
            sourceId, meta.title().trim(), meta.type(), meta.date(), userId, meta.departmentId(), meta.visibility(), true);
        SourceVersionRecord version = new SourceVersionRecord(versionId, sourceId, 1, objectKey, hash, "pending", false);
        try {
            repository.createSource(source, "restricted".equals(meta.visibility()) ? meta.acl() : List.of(), version);
        } catch (RuntimeException ex) {
            removeQuietly(objectKey);
            throw ex;
        }
        return requestIngestion(source, version);
    }

    private SourceResponse requestIngestion(SourceRecord source, SourceVersionRecord version) {
        RagIngestionResult result = rag.ingest(
            source.id(), version.id(), version.version(), source.sourceType(), version.objectKey(), version.contentHash());

        String status = result.status();
        if (result.isCompleted()) {
            repository.markVersionCompleted(source.id(), version.id());
        } else {
            repository.updateVersionStatus(version.id(), status);
        }
        return new SourceResponse(
            source.id(), version.id(), version.version(), source.title(), source.sourceType(),
            source.sourceDate(), source.visibility(), source.active(), status, result.isCompleted());
    }

    private SourceRecord requireManageable(UUID userId, boolean admin, UUID sourceId) {
        SourceRecord source = repository.findSource(sourceId)
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        if (!admin && !source.createdBy().equals(userId)) {
            // Nao revela a existencia de fontes de terceiros.
            throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        }
        return source;
    }

    private void validateMeta(NewSource meta, int size) {
        if (meta.title() == null || meta.title().isBlank() || meta.title().length() > 255) {
            throw new IllegalArgumentException("Titulo obrigatorio (ate 255 caracteres).");
        }
        if (meta.date() == null) {
            throw new IllegalArgumentException("Data da fonte obrigatoria.");
        }
        if (meta.visibility() == null || !VISIBILITIES.contains(meta.visibility())) {
            throw new IllegalArgumentException("Visibilidade invalida. Use internal ou restricted.");
        }
        boolean restricted = "restricted".equals(meta.visibility());
        if (restricted && meta.acl().isEmpty()) {
            throw new IllegalArgumentException("Fonte restrita exige ao menos uma regra de acesso.");
        }
        if (!restricted && !meta.acl().isEmpty()) {
            throw new IllegalArgumentException("Regras de acesso so se aplicam a fontes restritas.");
        }
        if (size > maxBytes) {
            throw new IllegalArgumentException("Arquivo acima do limite de " + maxBytes + " bytes.");
        }
    }

    private static NewSource withType(NewSource m, String type) {
        return new NewSource(m.title(), type, m.date(), m.visibility(), m.departmentId(), m.acl());
    }

    private void removeQuietly(String objectKey) {
        try {
            storage.delete(objectKey);
        } catch (RuntimeException ignored) {
            // Objeto orfao e inofensivo (bucket privado); nao mascara o erro original.
        }
    }

    static String sanitizeFilename(String filename) {
        String name = filename == null ? "" : filename.replace('\\', '/');
        name = name.substring(name.lastIndexOf('/') + 1);
        name = name.replaceAll("[^A-Za-z0-9._-]", "_");
        if (name.length() > 100) {
            name = name.substring(name.length() - 100);
        }
        return name.isBlank() ? "arquivo" : name;
    }

    static String extensionOf(String filename) {
        int dot = filename.lastIndexOf('.');
        return dot < 0 ? "" : filename.substring(dot + 1).toLowerCase(Locale.ROOT);
    }

    private static String contentTypeFor(String extension) {
        return switch (extension) {
            case "pdf" -> "application/pdf";
            case "docx" -> "application/vnd.openxmlformats-officedocument.wordprocessingml.document";
            case "eml" -> "message/rfc822";
            default -> "text/plain; charset=utf-8";
        };
    }

    static String sha256(byte[] content) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(content);
            StringBuilder sb = new StringBuilder(digest.length * 2);
            for (byte b : digest) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}
