package com.devs2blu.backend_java.shared.config;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.verifyNoMoreInteractions;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import com.devs2blu.backend_java.auth.controller.InternalAccessController;
import com.devs2blu.backend_java.auth.service.InternalAccessService;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devs2blu.backend_java.auth.security.InternalServiceAuthFilter;
import com.devs2blu.backend_java.auth.security.JwtAuthenticationFilter;
import com.devs2blu.backend_java.auth.security.JwtService;
import com.devs2blu.backend_java.shared.health.HealthController;
import java.util.List;
import java.util.UUID;
import javax.sql.DataSource;
import org.junit.jupiter.api.Test;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.mock.web.MockServletContext;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.context.support.AnnotationConfigWebApplicationContext;
import org.springframework.web.servlet.config.annotation.EnableWebMvc;

class SecurityConfigTest {

    private static final String TEST_RAG_JAVA_TOKEN = "rag-to-java-test-token";

    private static JwtService createTestJwtService() {
        return new JwtService(
            "chave-teste-com-pelo-menos-32-caracteres-1234",
            "oraculo-digital-auth",
            "oraculo-digital-services",
            3600000L
        );
    }

    private static InternalServiceAuthFilter createTestInternalFilter() {
        return new InternalServiceAuthFilter(TEST_RAG_JAVA_TOKEN);
    }

    @Test
    void passwordEncoderUsesBcryptAndMatchesRawPassword() {
        SecurityConfig config = new SecurityConfig(
            new JwtAuthenticationFilter(createTestJwtService()),
            createTestInternalFilter()
        );
        PasswordEncoder encoder = config.passwordEncoder();

        String raw = "SenhaFicticia@2026";
        String encoded = encoder.encode(raw);

        assertThat(encoded).isNotEqualTo(raw);
        assertThat(encoded).startsWith("$2");
        assertThat(encoder.matches(raw, encoded)).isTrue();
        assertThat(encoder.matches("SenhaErrada", encoded)).isFalse();
    }

    @Test
    void createUserRequiresAdminRoleAndInternalRoutesRequireServiceToken() throws Exception {
        AnnotationConfigWebApplicationContext context = new AnnotationConfigWebApplicationContext();
        context.setServletContext(new MockServletContext());
        context.register(TestWebSecurityContext.class);
        context.refresh();

        MockMvc mockMvc = MockMvcBuilders.webAppContextSetup(context)
            .apply(springSecurity())
            .build();

        JwtService jwtService = createTestJwtService();
        UUID collaboratorId = UUID.randomUUID();

        String collaboratorToken = jwtService.generateToken(
            collaboratorId,
            "colaborador@email.com",
            List.of("COLABORADOR"),
            List.of("Engenharia")
        );
        String adminToken = jwtService.generateToken(
            UUID.randomUUID(),
            "admin@email.com",
            List.of("ADMIN"),
            List.of("Engenharia")
        );

        // 1. Requisição anônima (sem JWT) é bloqueada
        mockMvc.perform(post("/api/users"))
            .andExpect(status().isForbidden());

        // 2. Usuário autenticado sem papel ADMIN é bloqueado
        mockMvc.perform(post("/api/users")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + collaboratorToken))
            .andExpect(status().isForbidden());

        // 3. Usuário autenticado com papel ADMIN consegue cadastrar
        mockMvc.perform(post("/api/users")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + adminToken))
            .andExpect(status().isCreated());

        // 4. Rota interna /internal/** sem X-Service-Token ou com token inválido falha fechado (401)
        mockMvc.perform(get("/internal/access/sources"))
            .andExpect(status().isUnauthorized());

        mockMvc.perform(get("/internal/access/sources")
                .header(InternalServiceAuthFilter.SERVICE_TOKEN_HEADER, "token-errado"))
            .andExpect(status().isUnauthorized());

        // 5. Mesmo um ADMIN com JWT comum não acessa /internal/** sem X-Service-Token
        mockMvc.perform(get("/internal/access/sources")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + adminToken))
            .andExpect(status().isUnauthorized());

        // 6. Token interno sem JWT deve ser rejeitado
        mockMvc.perform(get("/internal/access/sources")
                .header(InternalServiceAuthFilter.SERVICE_TOKEN_HEADER,
                    TEST_RAG_JAVA_TOKEN))
            .andExpect(status().isUnauthorized());

        // 7. Token interno valido com JWT invalido
        mockMvc.perform(get("/internal/access/sources")
                .header(InternalServiceAuthFilter.SERVICE_TOKEN_HEADER,
                    TEST_RAG_JAVA_TOKEN)
                .header(HttpHeaders.AUTHORIZATION, "Bearer invalido"))
            .andExpect(status().isUnauthorized());

        // 8. JWT valido com token interno invalido
        mockMvc.perform(get("/internal/access/sources")
                .header(InternalServiceAuthFilter.SERVICE_TOKEN_HEADER,
                    "token-errado")
                .header(HttpHeaders.AUTHORIZATION,
                    "Bearer " + collaboratorToken))
            .andExpect(status().isUnauthorized());

        InternalAccessService accessService =
            context.getBean(InternalAccessService.class);

        verifyNoInteractions(accessService);

        when(accessService.listAuthorizedSources(collaboratorId))
            .thenReturn(List.of());

        // 9. Ambos os tokens validos
        mockMvc.perform(get("/internal/access/sources")
                .header(InternalServiceAuthFilter.SERVICE_TOKEN_HEADER,
                    TEST_RAG_JAVA_TOKEN)
                .header(HttpHeaders.AUTHORIZATION,
                    "Bearer " + collaboratorToken))
            .andExpect(status().isOk())
            .andExpect(content().json("[]"));

        // 10. Tentativa de consultar outro usuario
        mockMvc.perform(get("/internal/access/sources")
                .header(InternalServiceAuthFilter.SERVICE_TOKEN_HEADER,
                    TEST_RAG_JAVA_TOKEN)
                .header(HttpHeaders.AUTHORIZATION,
                    "Bearer " + collaboratorToken)
                .param("user_id", UUID.randomUUID().toString()))
            .andExpect(status().isOk())
            .andExpect(content().json("[]"));

        verify(accessService, org.mockito.Mockito.times(2))
            .listAuthorizedSources(collaboratorId);

        verifyNoMoreInteractions(accessService);

        // 7. Rotas públicas continuam acessíveis
        mockMvc.perform(get("/health"))
            .andExpect(status().isOk());

        context.close();
    }

    @Configuration
    @EnableWebMvc
    @Import(SecurityConfig.class)
    static class TestWebSecurityContext {

        @Bean
        JwtAuthenticationFilter jwtAuthenticationFilter() {
            return new JwtAuthenticationFilter(createTestJwtService());
        }

        @Bean
        InternalServiceAuthFilter internalServiceAuthFilter() {
            return createTestInternalFilter();
        }

        @Bean
        HealthController healthController() {
            return new HealthController(mock(DataSource.class));
        }

        @Bean
        InternalAccessService internalAccessService() {
            return mock(InternalAccessService.class);
        }

        @Bean
        InternalAccessController internalAccessController(
            InternalAccessService service
        ) {
            return new InternalAccessController(
                service, createTestJwtService()
            );
        }

        @Bean
        DummyTestController dummyTestController() {
            return new DummyTestController();
        }
    }

    @RestController
    static class DummyTestController {

        @PostMapping("/api/users")
        @ResponseStatus(HttpStatus.CREATED)
        @PreAuthorize("hasRole('ADMIN')")
        public String createUser() {
            return "created";
        }


    }
}