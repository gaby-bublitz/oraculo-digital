package com.devs2blu.backend_java.auth.controller;

import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

import com.devs2blu.backend_java.auth.dto.response.AuthorizedSourceResponse;
import com.devs2blu.backend_java.auth.security.JwtService;
import com.devs2blu.backend_java.auth.service.InternalAccessService;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

@ExtendWith(MockitoExtension.class)
class InternalAccessControllerTest {

    @Mock
    private InternalAccessService internalAccessService;

    private MockMvc mockMvc;
    private JwtService jwtService;

    @BeforeEach
    void setUp() {
        jwtService = new JwtService(
            "chave-ficticia-exclusiva-para-testes-123456",
            "oraculo-digital-auth",
            "oraculo-digital-services",
            3600000L
        );

        mockMvc = MockMvcBuilders.standaloneSetup(
            new InternalAccessController(
                internalAccessService,
                jwtService
            )
        ).build();
    }

    private String bearer(UUID userId) {
        return "Bearer " + jwtService.generateToken(
            userId,
            "teste@example.com",
            List.of("COLABORADOR"),
            List.of("Operacoes")
        );
    }

    @Test
    void returnsAuthorizedSourcesFromJwtIdentity() throws Exception {
        UUID userId = UUID.randomUUID();
        UUID sourceId = UUID.randomUUID();
        UUID versionId = UUID.randomUUID();

        when(internalAccessService.listAuthorizedSources(userId))
            .thenReturn(List.of(
                new AuthorizedSourceResponse(
                    sourceId, versionId,
                    "document", "Procedimento de teste",
                    LocalDate.of(2026, 12, 9)
                )
            ));

        mockMvc.perform(get("/internal/access/sources")
                .header("Authorization", bearer(userId)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$[0].source_id")
                .value(sourceId.toString()))
            .andExpect(jsonPath("$[0].source_version_id")
                .value(versionId.toString()))
            .andExpect(jsonPath("$[0].type").value("document"))
            .andExpect(jsonPath("$[0].title").value("Procedimento de teste"))
            .andExpect(jsonPath("$[0].date").value("2026-12-09"));
    }

    @Test
    void ignoresUserIdSuppliedByCaller() throws Exception {
        UUID userId = UUID.randomUUID();
        UUID anotherUser = UUID.randomUUID();

        when(internalAccessService.listAuthorizedSources(userId))
            .thenReturn(List.of());

        mockMvc.perform(get("/internal/access/sources")
                .header("Authorization", bearer(userId))
                .param("user_id", anotherUser.toString()))
            .andExpect(status().isOk())
            .andExpect(content().json("[]"));

        verify(internalAccessService)
            .listAuthorizedSources(userId);

        verify(internalAccessService, never())
            .listAuthorizedSources(anotherUser);
    }

    @Test
    void rejectsMissingJwt() throws Exception {
        mockMvc.perform(get("/internal/access/sources"))
            .andExpect(status().isUnauthorized());

        verifyNoInteractions(internalAccessService);
    }

    @Test
    void rejectsInvalidJwt() throws Exception {
        mockMvc.perform(get("/internal/access/sources")
                .header("Authorization", "Bearer invalido"))
            .andExpect(status().isUnauthorized());

        verifyNoInteractions(internalAccessService);
    }
}
