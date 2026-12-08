package com.devs2blu.backend_java.shared.config;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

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
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.context.support.AnnotationConfigWebApplicationContext;
import org.springframework.web.servlet.config.annotation.EnableWebMvc;

class SecurityConfigTest {

    private static JwtService createTestJwtService() {
        return new JwtService(
            "chave-teste-com-pelo-menos-32-caracteres-1234",
            "oraculo-digital-auth",
            "oraculo-digital-services",
            3600000L
        );
    }

    @Test
    void passwordEncoderUsesBcryptAndMatchesRawPassword() {
        SecurityConfig config = new SecurityConfig(new JwtAuthenticationFilter(createTestJwtService()));
        PasswordEncoder encoder = config.passwordEncoder();

        String raw = "SenhaFicticia@2026";
        String encoded = encoder.encode(raw);

        assertThat(encoded).isNotEqualTo(raw);
        assertThat(encoded).startsWith("$2");
        assertThat(encoder.matches(raw, encoded)).isTrue();
        assertThat(encoder.matches("SenhaErrada", encoded)).isFalse();
    }

    @Test
    void createUserRequiresAdminRoleAndBlocksUnauthenticatedOrNonAdminUsers() throws Exception {
        AnnotationConfigWebApplicationContext context = new AnnotationConfigWebApplicationContext();
        context.setServletContext(new MockServletContext());
        context.register(TestWebSecurityContext.class);
        context.refresh();

        MockMvc mockMvc = MockMvcBuilders.webAppContextSetup(context)
            .apply(springSecurity())
            .build();

        JwtService jwtService = createTestJwtService();
        String collaboratorToken = jwtService.generateToken(
            UUID.randomUUID(),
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

        // 2. Usuário autenticado sem papel ADMIN (ex: COLABORADOR) é bloqueado (evita elevação de privilégio)
        mockMvc.perform(post("/api/users")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + collaboratorToken))
            .andExpect(status().isForbidden());

        // 3. Usuário autenticado com papel ADMIN consegue cadastrar
        mockMvc.perform(post("/api/users")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + adminToken))
            .andExpect(status().isCreated());

        // 4. Rotas públicas continuam acessíveis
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
        HealthController healthController() {
            return new HealthController(mock(DataSource.class));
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