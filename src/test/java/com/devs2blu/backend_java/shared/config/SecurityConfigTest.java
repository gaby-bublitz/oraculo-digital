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
import javax.sql.DataSource;
import org.junit.jupiter.api.Test;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Import;
import org.springframework.mock.web.MockServletContext;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.context.support.AnnotationConfigWebApplicationContext;
import org.springframework.web.servlet.config.annotation.EnableWebMvc;

class SecurityConfigTest {

    private static JwtAuthenticationFilter createTestJwtFilter() {
        JwtService jwtService = new JwtService(
            "chave-teste-com-pelo-menos-32-caracteres-1234",
            "oraculo-digital-auth",
            "oraculo-digital-services",
            3600000L
        );
        return new JwtAuthenticationFilter(jwtService);
    }

    @Test
    void passwordEncoderUsesBcryptAndMatchesRawPassword() {
        SecurityConfig config = new SecurityConfig(createTestJwtFilter());
        PasswordEncoder encoder = config.passwordEncoder();

        String raw = "SenhaFicticia@2026";
        String encoded = encoder.encode(raw);

        assertThat(encoded).isNotEqualTo(raw);
        assertThat(encoded).startsWith("$2");
        assertThat(encoder.matches(raw, encoded)).isTrue();
        assertThat(encoder.matches("SenhaErrada", encoded)).isFalse();
    }

    @Test
    void publicEndpointsAreAccessibleAndProtectedEndpointsDenyUnauthenticatedRequests() throws Exception {
        AnnotationConfigWebApplicationContext context = new AnnotationConfigWebApplicationContext();
        context.setServletContext(new MockServletContext());
        context.register(TestWebSecurityContext.class);
        context.refresh();

        MockMvc mockMvc = MockMvcBuilders.webAppContextSetup(context)
            .apply(springSecurity())
            .build();

        // Rotas públicas (/health e /api/auth/login) devem ser acessíveis sem token
        mockMvc.perform(get("/health"))
            .andExpect(status().isOk());

        mockMvc.perform(post("/api/auth/login"))
            .andExpect(status().isOk());

        // Rotas protegidas devem bloquear requisições sem token JWT
        mockMvc.perform(get("/api/users/me"))
            .andExpect(status().isForbidden());

        mockMvc.perform(get("/internal/access/sources"))
            .andExpect(status().isForbidden());

        context.close();
    }

    @Configuration
    @EnableWebMvc
    @Import(SecurityConfig.class)
    static class TestWebSecurityContext {

        @Bean
        JwtAuthenticationFilter jwtAuthenticationFilter() {
            return createTestJwtFilter();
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

        @PostMapping("/api/auth/login")
        public String login() {
            return "ok";
        }

        @GetMapping("/api/users/me")
        public String me() {
            return "ok";
        }

        @GetMapping("/internal/access/sources")
        public String internalSources() {
            return "ok";
        }
    }
}