package com.devs2blu.backend_java.auth.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import com.devs2blu.backend_java.auth.domain.Department;
import com.devs2blu.backend_java.auth.domain.Membership;
import com.devs2blu.backend_java.auth.domain.Role;
import com.devs2blu.backend_java.auth.domain.User;
import com.devs2blu.backend_java.auth.dto.request.CreateUserRequest;
import com.devs2blu.backend_java.auth.dto.response.UserResponse;
import com.devs2blu.backend_java.auth.repository.DepartmentRepository;
import com.devs2blu.backend_java.auth.repository.MembershipRepository;
import com.devs2blu.backend_java.auth.repository.RoleRepository;
import com.devs2blu.backend_java.auth.repository.UserRepository;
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
class UserServiceTest {

    @Mock
    private UserRepository userRepository;

    @Mock
    private DepartmentRepository departmentRepository;

    @Mock
    private RoleRepository roleRepository;

    @Mock
    private MembershipRepository membershipRepository;

    private PasswordEncoder passwordEncoder;
    private UserService userService;

    @BeforeEach
    void setUp() {
        passwordEncoder = new BCryptPasswordEncoder();
        userService = new UserService(
            userRepository,
            departmentRepository,
            roleRepository,
            membershipRepository,
            passwordEncoder
        );
    }

    @Test
    void createUserSavesNormalizedEmailEncodedPasswordAndMembership() {
        UUID userId = UUID.randomUUID();
        UUID deptId = UUID.fromString("11111111-1111-4111-8111-111111111101");
        UUID roleId = UUID.fromString("22222222-2222-4222-8222-222222222202");

        Department department = Department.builder().id(deptId).name("Engenharia").active(true).build();
        Role role = Role.builder().id(roleId).name("TECH_LEAD").build();

        User savedUser = User.builder()
            .id(userId)
            .name("Amanda Lima")
            .email("manda@email.com")
            .passwordHash(passwordEncoder.encode("123ABC"))
            .active(true)
            .createdAt(OffsetDateTime.now())
            .build();

        Membership savedMembership = Membership.builder()
            .id(UUID.randomUUID())
            .user(savedUser)
            .department(department)
            .role(role)
            .active(true)
            .build();

        when(userRepository.existsByEmailIgnoreCase("MANDA@email.com")).thenReturn(false);
        when(userRepository.save(any(User.class))).thenReturn(savedUser);
        when(departmentRepository.findById(deptId)).thenReturn(Optional.of(department));
        when(roleRepository.findById(roleId)).thenReturn(Optional.of(role));
        when(userRepository.findById(userId)).thenReturn(Optional.of(savedUser));
        when(membershipRepository.findByUserIdAndActiveTrue(userId)).thenReturn(List.of(savedMembership));

        CreateUserRequest request = new CreateUserRequest("  Amanda Lima ", "MANDA@email.com", "123ABC", deptId, roleId);
        UserResponse response = userService.createUser(request);

        assertThat(response.id()).isEqualTo(userId);
        assertThat(response.email()).isEqualTo("manda@email.com");
        assertThat(response.memberships()).hasSize(1);
        assertThat(response.memberships().get(0).departmentName()).isEqualTo("Engenharia");
        assertThat(response.memberships().get(0).roleName()).isEqualTo("TECH_LEAD");
        verify(membershipRepository).save(any(Membership.class));
    }

    @Test
    void createUserThrowsConflictWhenEmailAlreadyExists() {
        when(userRepository.existsByEmailIgnoreCase("manda@email.com")).thenReturn(true);

        CreateUserRequest request = new CreateUserRequest("Amanda", "manda@email.com", "123ABC", null, null);

        assertThatThrownBy(() -> userService.createUser(request))
            .isInstanceOf(ResponseStatusException.class)
            .satisfies(ex -> assertThat(((ResponseStatusException) ex).getStatusCode()).isEqualTo(HttpStatus.CONFLICT));

        verifyNoInteractions(membershipRepository);
    }

    @Test
    void createUserThrowsBadRequestWhenDepartmentDoesNotExist() {
        UUID userId = UUID.randomUUID();
        UUID invalidDeptId = UUID.randomUUID();
        UUID roleId = UUID.randomUUID();

        User savedUser = User.builder().id(userId).name("Amanda").email("manda@email.com").active(true).build();

        when(userRepository.existsByEmailIgnoreCase("manda@email.com")).thenReturn(false);
        when(userRepository.save(any(User.class))).thenReturn(savedUser);
        when(departmentRepository.findById(invalidDeptId)).thenReturn(Optional.empty());

        CreateUserRequest request = new CreateUserRequest("Amanda", "manda@email.com", "123ABC", invalidDeptId, roleId);

        assertThatThrownBy(() -> userService.createUser(request))
            .isInstanceOf(ResponseStatusException.class)
            .satisfies(ex -> assertThat(((ResponseStatusException) ex).getStatusCode()).isEqualTo(HttpStatus.BAD_REQUEST));
    }

    @Test
    void getUserProfileThrowsNotFoundWhenUserIsInactive() {
        UUID userId = UUID.randomUUID();
        User inactiveUser = User.builder().id(userId).name("Inativo").email("off@email.com").active(false).build();

        when(userRepository.findById(userId)).thenReturn(Optional.of(inactiveUser));

        assertThatThrownBy(() -> userService.getUserProfile(userId))
            .isInstanceOf(ResponseStatusException.class)
            .satisfies(ex -> assertThat(((ResponseStatusException) ex).getStatusCode()).isEqualTo(HttpStatus.NOT_FOUND));
    }
}