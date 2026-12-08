package com.devs2blu.backend_java.auth.service;

import com.devs2blu.backend_java.auth.domain.User;
import com.devs2blu.backend_java.auth.dto.MembershipSummaryDto;
import com.devs2blu.backend_java.auth.dto.request.*;
import com.devs2blu.backend_java.auth.dto.response.*;
import com.devs2blu.backend_java.auth.repository.UserRepository;
import com.devs2blu.backend_java.auth.security.JwtService;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final UserService userService;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public AuthService(
        UserRepository userRepository,
        UserService userService,
        PasswordEncoder passwordEncoder,
        JwtService jwtService
    ) {
        this.userRepository = userRepository;
        this.userService = userService;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    @Transactional(readOnly = true)
    public LoginResponse login(LoginRequest request) {
    	
        User user = userRepository.findByEmailIgnoreCase(request.email().trim())
            .filter(u -> Boolean.TRUE.equals(u.getActive()))
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Credenciais inválidas."));

        if (!passwordEncoder.matches(request.password(), user.getPasswordHash())) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Credenciais inválidas.");
        }

        UserResponse profile = userService.getUserProfile(user.getId());

        List<String> roles = profile.memberships().stream()
            .map(MembershipSummaryDto::roleName)
            .distinct()
            .toList();

        List<String> departments = profile.memberships().stream()
            .map(MembershipSummaryDto::departmentName)
            .distinct()
            .toList();

        String token = jwtService.generateToken(user.getId(), user.getEmail(), roles, departments);

        return new LoginResponse(token, "Bearer", jwtService.getExpirationSeconds(), profile);
    }
}