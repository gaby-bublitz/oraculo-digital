package com.devs2blu.backend_java.knowledge.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.devs2blu.backend_java.auth.service.InternalAccessService;
import com.devs2blu.backend_java.knowledge.domain.AclEntry;
import com.devs2blu.backend_java.knowledge.domain.NewSource;
import com.devs2blu.backend_java.knowledge.dto.SourceResponse;
import com.devs2blu.backend_java.knowledge.rag.RagIngestionClient;
import com.devs2blu.backend_java.knowledge.rag.RagIngestionResult;
import com.devs2blu.backend_java.knowledge.repository.KnowledgeRepository;
import com.devs2blu.backend_java.knowledge.storage.ObjectStorage;
import com.devs2blu.backend_java.knowledge.storage.StorageUnavailableException;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;

class SourceServiceTest {

    private KnowledgeRepository repository;
    private ObjectStorage storage;
    private RagIngestionClient rag;
    private InternalAccessService accessService;
    private SourceService service;

    private final UUID userId = UUID.randomUUID();
    private final byte[] content = "conteudo ficticio".getBytes(StandardCharsets.UTF_8);

    @BeforeEach
    void setUp() {
        repository = mock(KnowledgeRepository.class);
        storage = mock(ObjectStorage.class);
        rag = mock(RagIngestionClient.class);
        accessService = mock(InternalAccessService.class);
        service = new SourceService(repository, storage, rag, accessService, 1024L);
    }

    private NewSource meta(String type, String visibility, List<AclEntry> acl) {
        return new NewSource("Manual de acessos", type, LocalDate.of(2026, 12, 1), visibility, null, acl);
    }

    private void ragReturns(String status) {
        when(rag.ingest(any(), any(), anyInt(), anyString(), anyString(), anyString()))
            .thenReturn(new RagIngestionResult(status));
    }

    @Test
    void uploadCompletedMarksVersionAsCurrent() {
        ragReturns("completed");

        SourceResponse response = service.upload(userId, meta("document", "internal", List.of()), "manual.pdf", content);

        assertThat(response.status()).isEqualTo("completed");
        assertThat(response.current()).isTrue();
        verify(storage).put(anyString(), eq(content), eq("application/pdf"));
        verify(repository).markVersionCompleted(eq(response.sourceId()), eq(response.sourceVersionId()));
    }

    @Test
    void uploadWithRagDisabledKeepsVersionPendingAndNotCurrent() {
        ragReturns("pending");

        SourceResponse response = service.upload(userId, meta("email", "internal", List.of()), "msg.eml", content);

        assertThat(response.status()).isEqualTo("pending");
        assertThat(response.current()).isFalse();
        verify(repository, never()).markVersionCompleted(any(), any());
        verify(repository).updateVersionStatus(eq(response.sourceVersionId()), eq("pending"));
    }

    @Test
    void ragFailureKeepsSourceWithFailedStatus() {
        ragReturns("failed");

        SourceResponse response = service.upload(userId, meta("whatsapp", "internal", List.of()), "chat.txt", content);

        assertThat(response.status()).isEqualTo("failed");
        verify(repository, never()).markVersionCompleted(any(), any());
    }

    @Test
    void rejectsExtensionNotAllowedForType() {
        assertThatThrownBy(() -> service.upload(userId, meta("whatsapp", "internal", List.of()), "chat.pdf", content))
            .isInstanceOf(IllegalArgumentException.class);
        verify(storage, never()).put(any(), any(), any());
    }

    @Test
    void rejectsUnknownTypeAndEmptyFileAndOversizedFile() {
        assertThatThrownBy(() -> service.upload(userId, meta("video", "internal", List.of()), "a.txt", content))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> service.upload(userId, meta("document", "internal", List.of()), "a.txt", new byte[0]))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> service.upload(userId, meta("document", "internal", List.of()), "a.txt", new byte[2048]))
            .isInstanceOf(IllegalArgumentException.class);
        verify(storage, never()).put(any(), any(), any());
    }

    @Test
    void restrictedSourceRequiresAclAndInternalRejectsAcl() {
        assertThatThrownBy(() -> service.upload(userId, meta("document", "restricted", List.of()), "a.txt", content))
            .isInstanceOf(IllegalArgumentException.class);
        List<AclEntry> acl = List.of(new AclEntry(UUID.randomUUID(), null));
        assertThatThrownBy(() -> service.upload(userId, meta("document", "internal", acl), "a.txt", content))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void storageFailureReturns503WithoutPersistingMetadata() {
        doThrow(new StorageUnavailableException("falha", null)).when(storage).put(any(), any(), any());

        assertThatThrownBy(() -> service.upload(userId, meta("document", "internal", List.of()), "a.txt", content))
            .isInstanceOf(ResponseStatusException.class)
            .hasMessageContaining("503");
        verify(repository, never()).createSource(any(), any(), any());
    }

    @Test
    void experienceIsRegisteredAsExperienceType() {
        ragReturns("pending");

        SourceResponse response = service.registerExperience(userId, meta("ignored", "internal", List.of()), "Aprendi X");

        assertThat(response.type()).isEqualTo("experience");
        verify(storage).put(anyString(), any(), eq("text/plain; charset=utf-8"));
    }

    @Test
    void sanitizesFilenameAndExtractsExtension() {
        assertThat(SourceService.sanitizeFilename("../../etc/passwd.TXT")).isEqualTo("passwd.TXT");
        assertThat(SourceService.sanitizeFilename("meu arquivo (1).pdf")).isEqualTo("meu_arquivo__1_.pdf");
        assertThat(SourceService.extensionOf("passwd.TXT")).isEqualTo("txt");
    }

    @Test
    void aclParsingAcceptsEitherSideButNotNeither() {
        UUID dept = UUID.randomUUID();
        UUID role = UUID.randomUUID();
        assertThat(AclEntry.parse(dept + ":")).isEqualTo(new AclEntry(dept, null));
        assertThat(AclEntry.parse(":" + role)).isEqualTo(new AclEntry(null, role));
        assertThat(AclEntry.parse(dept + ":" + role)).isEqualTo(new AclEntry(dept, role));
        assertThatThrownBy(() -> AclEntry.parse(":")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> AclEntry.parse("abc:def")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> AclEntry.parse("semdoispontos")).isInstanceOf(IllegalArgumentException.class);
    }
}
