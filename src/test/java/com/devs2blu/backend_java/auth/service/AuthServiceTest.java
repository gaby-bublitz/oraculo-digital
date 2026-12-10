package com.devs2blu.backend_java.auth.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import com.devs2blu.backend_java.auth.domain.User;
import com.devs2blu.backend_java.auth.dto.MembershipSummaryDto;
import com.devs2blu.backend_java.auth.dto.request.LoginRequest;
import com.devs2blu.backend_java.auth.dto.response.LoginResponse;
import com.devs2blu.backend_java.auth.dto.response.UserResponse;
import com.devs2blu.backend_java.auth.repository.UserRepository;
import com.devs2blu.backend_java.auth.security.JwtService;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.server.ResponseStatusException;

@ExtendWith(MockitoExtension.class)
class AuthServiceTest {

    @Mock
    private UserRepository userRepository;

    @Mock
    private UserService userService;

    private PasswordEncoder passwordEncoder;
    private JwtService jwtService;
    private AuthService authService;

    @BeforeEach
    void setUp() {
        passwordEncoder = new BCryptPasswordEncoder();
        jwtService = new JwtService(
            "chave-teste-segura-com-minimo-32-caracteres-1234",
            "oraculo-digital-auth",
            "oraculo-digital-services",
            28800000L
        );
        authService = new AuthService(userRepository, userService, passwordEncoder, jwtService);
    }

    @Test
    void loginReturnsJwtTokenAndProfileWhenCredentialsAreValid() {
        UUID userId = UUID.randomUUID();
        User user = User.builder()
            .id(userId)
            .name("Amanda Lima de Souza")
            .email("manda@email.com")
            .passwordHash(passwordEncoder.encode("123ABC"))
            .active(true)
            .createdAt(OffsetDateTime.now())
            .build();

        UserResponse profile = new UserResponse(
            userId,
            "Amanda Lima de Souza",
            "manda@email.com",
            true,
            user.getCreatedAt(),
            List.of(new MembershipSummaryDto(
                    UUID.randomUUID(),
                    UUID.fromString("11111111-1111-4111-8111-111111111101"),
                    "Engenharia",
                    UUID.fromString("22222222-2222-4222-8222-222222222202"),
                    "TECH_LEAD"
            ))
        );

        when(userRepository.findByEmailIgnoreCase("MANDA@email.com")).thenReturn(Optional.of(user));
        when(userService.getUserProfile(userId)).thenReturn(profile);

        LoginResponse response = authService.login(new LoginRequest("  MANDA@email.com ", "123ABC"));

        assertThat(response.tokenType()).isEqualTo("Bearer");
        assertThat(response.expiresInSeconds()).isEqualTo(28800L);
        assertThat(response.accessToken()).isNotBlank();
        assertThat(response.user().email()).isEqualTo("manda@email.com");

        var claims = jwtService.parseAndValidate(response.accessToken());
        assertThat(claims.getSubject()).isEqualTo(userId.toString());
        assertThat(claims.get("roles", List.class)).containsExactly("TECH_LEAD");
        assertThat(claims.get("departments", List.class)).containsExactly("Engenharia");
    }

    @Test
    void loginThrowsUnauthorizedWhenPasswordDoesNotMatch() {
        User user = User.builder()
            .id(UUID.randomUUID())
            .name("Amanda Lima")
            .email("manda@email.com")
            .passwordHash(passwordEncoder.encode("123ABC"))
            .active(true)
            .build();

        when(userRepository.findByEmailIgnoreCase("manda@email.com")).thenReturn(Optional.of(user));

        assertThatThrownBy(() -> authService.login(new LoginRequest("manda@email.com", "SenhaErrada")))
            .isInstanceOf(ResponseStatusException.class)
            .satisfies(ex -> assertThat(((ResponseStatusException) ex).getStatusCode()).isEqualTo(HttpStatus.UNAUTHORIZED));

        verifyNoInteractions(userService);
    }

    @Test
    void loginThrowsUnauthorizedWhenUserDoesNotExist() {
        when(userRepository.findByEmailIgnoreCase("naoexiste@email.com")).thenReturn(Optional.empty());

        assertThatThrownBy(() -> authService.login(new LoginRequest("naoexiste@email.com", "123ABC")))
            .isInstanceOf(ResponseStatusException.class)
            .satisfies(ex -> assertThat(((ResponseStatusException) ex).getStatusCode()).isEqualTo(HttpStatus.UNAUTHORIZED));

        verifyNoInteractions(userService);
    }

    @Test
    void loginThrowsUnauthorizedWhenUserIsInactive() {
        User inactiveUser = User.builder()
            .id(UUID.randomUUID())
            .name("Usuario Inativo")
            .email("inativo@email.com")
            .passwordHash(passwordEncoder.encode("123ABC"))
            .active(false)
            .build();

        when(userRepository.findByEmailIgnoreCase("inativo@email.com")).thenReturn(Optional.of(inactiveUser));

        assertThatThrownBy(() -> authService.login(new LoginRequest("inativo@email.com", "123ABC")))
            .isInstanceOf(ResponseStatusException.class)
            .satisfies(ex -> assertThat(((ResponseStatusException) ex).getStatusCode()).isEqualTo(HttpStatus.UNAUTHORIZED));

        verifyNoInteractions(userService);
    }
}