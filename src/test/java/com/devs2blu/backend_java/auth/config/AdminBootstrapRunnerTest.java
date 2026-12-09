package com.devs2blu.backend_java.auth.config;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import com.devs2blu.backend_java.auth.domain.Department;
import com.devs2blu.backend_java.auth.domain.Membership;
import com.devs2blu.backend_java.auth.domain.Role;
import com.devs2blu.backend_java.auth.domain.User;
import com.devs2blu.backend_java.auth.repository.DepartmentRepository;
import com.devs2blu.backend_java.auth.repository.MembershipRepository;
import com.devs2blu.backend_java.auth.repository.RoleRepository;
import com.devs2blu.backend_java.auth.repository.UserRepository;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.boot.DefaultApplicationArguments;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

@ExtendWith(MockitoExtension.class)
class AdminBootstrapRunnerTest {

    @Mock
    private UserRepository userRepository;

    @Mock
    private DepartmentRepository departmentRepository;

    @Mock
    private RoleRepository roleRepository;

    @Mock
    private MembershipRepository membershipRepository;

    private final PasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = {"   ", "123456", "SenhaFraca1", "semmaiuscula@123", "SEM_MINUSCULA@123", "SemSimbolo1234"})
    void constructorRejectsMissingBlankOrWeakAdminPassword(String invalidPassword) {
        assertThatThrownBy(() -> new AdminBootstrapRunner(
            userRepository,
            departmentRepository,
            roleRepository,
            membershipRepository,
            passwordEncoder,
            "admin@oraculodigital.local",
            invalidPassword
        )).isInstanceOf(IllegalStateException.class);

        verifyNoInteractions(userRepository, departmentRepository, roleRepository, membershipRepository);
    }

    @Test
    void runCreatesAdminUserAndMembershipWhenPasswordIsStrong() {
        UUID deptId = UUID.fromString("11111111-1111-4111-8111-111111111101");
        UUID roleId = UUID.fromString("22222222-2222-4222-8222-222222222201");

        Department department = Department.builder().id(deptId).name("Engenharia").active(true).build();
        Role adminRole = Role.builder().id(roleId).name("ADMIN").build();
        User savedAdmin = User.builder().id(UUID.randomUUID()).email("admin@oraculodigital.local").active(true).build();

        when(userRepository.existsByEmailIgnoreCase("admin@oraculodigital.local")).thenReturn(false);
        when(departmentRepository.findById(deptId)).thenReturn(Optional.of(department));
        when(roleRepository.findById(roleId)).thenReturn(Optional.of(adminRole));
        when(userRepository.save(any(User.class))).thenReturn(savedAdmin);

        AdminBootstrapRunner runner = new AdminBootstrapRunner(
            userRepository,
            departmentRepository,
            roleRepository,
            membershipRepository,
            passwordEncoder,
            "admin@oraculodigital.local",
            "AdminFicticio@2026"
        );

        runner.run(new DefaultApplicationArguments());

        verify(userRepository).save(any(User.class));
        verify(membershipRepository).save(any(Membership.class));
    }
}
