package com.devs2blu.backend_java.knowledge.service;

import com.devs2blu.backend_java.knowledge.dto.SourceMetadataResponse;
import com.devs2blu.backend_java.knowledge.repository.SourceMetadataRepository;
import java.util.Optional;
import java.util.UUID;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;

@Service
@ConditionalOnProperty(
    name = "knowledge.metadata.enabled",
    havingValue = "true"
)
public class SourceMetadataService {

    private final SourceMetadataRepository repository;

    public SourceMetadataService(
        SourceMetadataRepository repository
    ) {
        this.repository = repository;
    }

    public Optional<SourceMetadataResponse> findMetadata(
        UUID sourceId,
        UUID versionId
    ) {
        return repository.findMetadata(sourceId, versionId);
    }
}
