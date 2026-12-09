package com.devs2blu.backend_java.auth.service;

import com.devs2blu.backend_java.auth.domain.*;
import com.devs2blu.backend_java.auth.dto.MembershipSummaryDto;
import com.devs2blu.backend_java.auth.dto.request.*;
import com.devs2blu.backend_java.auth.dto.response.*;
import com.devs2blu.backend_java.auth.repository.*;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class UserService {

    private final UserRepository userRepository;
    private final DepartmentRepository departmentRepository;
    private final RoleRepository roleRepository;
    private final MembershipRepository membershipRepository;
    private final PasswordEncoder passwordEncoder;

    public UserService(
        UserRepository userRepository,
        DepartmentRepository departmentRepository,
        RoleRepository roleRepository,
        MembershipRepository membershipRepository,
        PasswordEncoder passwordEncoder
    ) {
        this.userRepository = userRepository;
        this.departmentRepository = departmentRepository;
        this.roleRepository = roleRepository;
        this.membershipRepository = membershipRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public UserResponse createUser(CreateUserRequest request) {
        if (userRepository.existsByEmailIgnoreCase(request.email())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "E-mail já cadastrado.");
        }

        User user = User.builder()
            .name(request.name().trim())
            .email(request.email().trim().toLowerCase())
            .passwordHash(passwordEncoder.encode(request.password()))
            .active(true)
            .build();

        user = userRepository.save(user);

        if (request.departmentId() != null && request.roleId() != null) {
            Department department = departmentRepository.findById(request.departmentId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "Departamento inválido."));
            Role role = roleRepository.findById(request.roleId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "Papel inválido."));

            Membership membership = Membership.builder()
                .user(user)
                .department(department)
                .role(role)
                .active(true)
                .build();
            membershipRepository.save(membership);
        }

        return getUserProfile(user.getId());
    }

    @Transactional(readOnly = true)
    public UserResponse getUserProfile(UUID userId) {
        User user = userRepository.findById(userId)
            .filter(u -> Boolean.TRUE.equals(u.getActive()))
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado ou inativo."));

        List<MembershipSummaryDto> memberships = membershipRepository.findByUserIdAndActiveTrue(userId)
            .stream()
            .filter(m -> Boolean.TRUE.equals(m.getDepartment().getActive()))
            .map(m -> new MembershipSummaryDto(
                m.getId(),
                m.getDepartment().getId(),
                m.getDepartment().getName(),
                m.getRole().getId(),
                m.getRole().getName()
            ))
            .toList();

        return new UserResponse(
            user.getId(),
            user.getName(),
            user.getEmail(),
            user.getActive(),
            user.getCreatedAt(),
            memberships
        );
    }
    
    @Transactional(readOnly = true)
    public List<UserResponse> listActiveUsers() {
        return userRepository.findAll().stream()
            .filter(u -> Boolean.TRUE.equals(u.getActive()))
            .map(u -> getUserProfile(u.getId()))
            .toList();
    }
}