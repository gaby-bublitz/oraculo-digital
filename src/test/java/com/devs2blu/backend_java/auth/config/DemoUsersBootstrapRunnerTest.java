package com.devs2blu.backend_java.auth.config;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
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
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.boot.DefaultApplicationArguments;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

@ExtendWith(MockitoExtension.class)
class DemoUsersBootstrapRunnerTest {

    @Mock
    private DepartmentRepository departmentRepository;

    @Mock
    private RoleRepository roleRepository;

    @Mock
    private UserRepository userRepository;

    @Mock
    private MembershipRepository membershipRepository;

    private DemoUsersBootstrapRunner runner;

    @BeforeEach
    void setUp() {
        runner = new DemoUsersBootstrapRunner(
            departmentRepository,
            roleRepository,
            userRepository,
            membershipRepository,
            new BCryptPasswordEncoder(),
            "SenhaTesteDemo@2026"
        );
    }

    @Test
    void createsSuporteDepartmentAndDemoUsersWhenMissing() throws Exception {
        UUID roleId = UUID.fromString("22222222-2222-4222-8222-222222222203");
        Role colaborador = Role.builder().id(roleId).name("COLABORADOR").build();
        Department operacoes = Department.builder().id(UUID.randomUUID()).name("Operacoes").active(true).build();
        Department suporte = Department.builder().id(UUID.randomUUID()).name("Suporte").active(true).build();

        when(roleRepository.findById(roleId)).thenReturn(Optional.of(colaborador));
        when(departmentRepository.findByNameIgnoreCase("Operacoes")).thenReturn(Optional.of(operacoes));
        when(departmentRepository.findByNameIgnoreCase("Suporte")).thenReturn(Optional.empty());
        when(departmentRepository.save(any(Department.class))).thenReturn(suporte);

        when(userRepository.findByEmailIgnoreCase("operacoes@oraculodigital.local")).thenReturn(Optional.empty());
        when(userRepository.findByEmailIgnoreCase("suporte@oraculodigital.local")).thenReturn(Optional.empty());
        when(userRepository.save(any(User.class))).thenAnswer(inv -> {
            User u = inv.getArgument(0);
            u.setId(UUID.randomUUID());
            return u;
        });
        when(membershipRepository.findByUserIdAndDepartmentIdAndRoleId(any(), any(), any()))
            .thenReturn(Optional.empty());

        runner.run(new DefaultApplicationArguments());

        verify(departmentRepository, times(1)).save(any(Department.class));
        verify(userRepository, times(2)).save(any(User.class));
        verify(membershipRepository, times(2)).save(any(Membership.class));
    }

    @Test
    void createsDepartmentButSkipsUsersWhenPasswordIsBlank() throws Exception {
        DemoUsersBootstrapRunner runnerWithoutPassword = new DemoUsersBootstrapRunner(
            departmentRepository,
            roleRepository,
            userRepository,
            membershipRepository,
            new BCryptPasswordEncoder(),
            ""
        );

        UUID roleId = UUID.fromString("22222222-2222-4222-8222-222222222203");
        Role colaborador = Role.builder().id(roleId).name("COLABORADOR").build();
        Department operacoes = Department.builder().id(UUID.randomUUID()).name("Operacoes").active(true).build();
        Department suporte = Department.builder().id(UUID.randomUUID()).name("Suporte").active(true).build();

        when(roleRepository.findById(roleId)).thenReturn(Optional.of(colaborador));
        when(departmentRepository.findByNameIgnoreCase("Operacoes")).thenReturn(Optional.of(operacoes));
        when(departmentRepository.findByNameIgnoreCase("Suporte")).thenReturn(Optional.empty());
        when(departmentRepository.save(any(Department.class))).thenReturn(suporte);

        runnerWithoutPassword.run(new DefaultApplicationArguments());

        verify(departmentRepository, times(1)).save(any(Department.class));
        verify(userRepository, never()).save(any());
    }

    @Test
    void doesNothingWhenRoleColaboradorIsNotSeededYet() throws Exception {
        when(roleRepository.findById(any())).thenReturn(Optional.empty());

        runner.run(new DefaultApplicationArguments());

        verify(departmentRepository, never()).save(any());
        verify(userRepository, never()).save(any());
    }
}