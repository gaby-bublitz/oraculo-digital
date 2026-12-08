package com.devs2blu.backend_java.shared.config;

import org.springframework.mock.web.MockServletContext;
import static org.assertj.core.api.Assertions.assertThat;

import static org.mockito.Mockito.mock;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devs2blu.backend_java.shared.health.HealthController;
import javax.sql.DataSource;
import org.junit.jupiter.api.Test;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Import;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.context.support.AnnotationConfigWebApplicationContext;
import org.springframework.web.servlet.config.annotation.EnableWebMvc;

class SecurityConfigTest {

    @Test
    void passwordEncoderUsesBcryptAndMatchesRawPassword() {
        SecurityConfig config = new SecurityConfig();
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
        context.register(TestWebSecurityContext.class);
        context.setServletContext(new MockServletContext());
        context.refresh();

        MockMvc mockMvc = MockMvcBuilders.webAppContextSetup(context)
            .apply(springSecurity())
            .build();

        // Rota pública (/health) deve responder 200 sem autenticação
        mockMvc.perform(get("/health"))
            .andExpect(status().isOk());

        // Rotas protegidas (pública de negócio e interna) devem bloquear requisições sem credencial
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
        HealthController healthController() {
            return new HealthController(mock(DataSource.class));
        }

        @Bean
        DummyProtectedController dummyProtectedController() {
            return new DummyProtectedController();
        }
    }

    @RestController
    static class DummyProtectedController {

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