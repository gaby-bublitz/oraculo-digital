package com.devs2blu.backend_java.knowledge.controller;

import com.devs2blu.backend_java.knowledge.domain.AclEntry;
import com.devs2blu.backend_java.knowledge.domain.NewSource;
import com.devs2blu.backend_java.knowledge.dto.KnowledgeRequest;
import com.devs2blu.backend_java.knowledge.dto.SourceResponse;
import com.devs2blu.backend_java.knowledge.service.SourceService;
import jakarta.validation.Valid;
import java.time.LocalDate;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/knowledge")
public class KnowledgeController {

    private final SourceService sourceService;

    public KnowledgeController(SourceService sourceService) {
        this.sourceService = sourceService;
    }

    /** Registra experiencia profissional (qualquer usuario autenticado). Visibilidade padrao: internal. */
    @PostMapping
    public ResponseEntity<SourceResponse> register(
        Authentication authentication,
        @Valid @RequestBody KnowledgeRequest request
    ) {
        List<AclEntry> acl = request.acl() == null
            ? List.of()
            : request.acl().stream().map(a -> new AclEntry(a.departmentId(), a.roleId())).toList();
        NewSource meta = new NewSource(
            request.title(),
            SourceService.TYPE_EXPERIENCE,
            request.date() == null ? LocalDate.now() : request.date(),
            request.visibility() == null ? "internal" : request.visibility(),
            request.departmentId(),
            acl
        );
        SourceResponse created = sourceService.registerExperience(
            SourceController.userId(authentication), meta, request.content());
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }
}
