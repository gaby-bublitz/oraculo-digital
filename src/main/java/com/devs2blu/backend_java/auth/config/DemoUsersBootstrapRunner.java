package com.devs2blu.backend_java.auth.config;

import com.devs2blu.backend_java.auth.domain.Department;
import com.devs2blu.backend_java.auth.domain.Membership;
import com.devs2blu.backend_java.auth.domain.Role;
import com.devs2blu.backend_java.auth.domain.User;
import com.devs2blu.backend_java.auth.repository.DepartmentRepository;
import com.devs2blu.backend_java.auth.repository.MembershipRepository;
import com.devs2blu.backend_java.auth.repository.RoleRepository;
import com.devs2blu.backend_java.auth.repository.UserRepository;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.core.annotation.Order;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
@Order(2)
@ConditionalOnProperty(name = "security.bootstrap-demo.enabled", havingValue = "true")
public class DemoUsersBootstrapRunner implements ApplicationRunner {

    private static final UUID COLABORADOR_ROLE_ID = UUID.fromString("22222222-2222-4222-8222-222222222203");

    private final DepartmentRepository departmentRepository;
    private final RoleRepository roleRepository;
    private final UserRepository userRepository;
    private final MembershipRepository membershipRepository;
    private final PasswordEncoder passwordEncoder;
    private final String demoPassword;

    public DemoUsersBootstrapRunner(
        DepartmentRepository departmentRepository,
        RoleRepository roleRepository,
        UserRepository userRepository,
        MembershipRepository membershipRepository,
        PasswordEncoder passwordEncoder,
        @Value("${security.bootstrap-demo.password:}") String demoPassword
    ) {
        this.departmentRepository = departmentRepository;
        this.roleRepository = roleRepository;
        this.userRepository = userRepository;
        this.membershipRepository = membershipRepository;
        this.passwordEncoder = passwordEncoder;
        this.demoPassword = demoPassword;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        Role colaborador = roleRepository.findById(COLABORADOR_ROLE_ID).orElse(null);
        if (colaborador == null) {
            return;
        }

        Department operacoes = departmentRepository.findByNameIgnoreCase("Operacoes")
            .orElseGet(() -> departmentRepository.save(
                Department.builder().name("Operacoes").active(true).build()
            ));

        Department suporte = departmentRepository.findByNameIgnoreCase("Suporte")
            .orElseGet(() -> departmentRepository.save(
                Department.builder().name("Suporte").active(true).build()
            ));

        if (demoPassword == null || demoPassword.isBlank()) {
            return;
        }

        ensureDemoUser("Carlos Mendes (Operacoes)", "operacoes@oraculodigital.local", demoPassword, operacoes, colaborador);
        ensureDemoUser("Juliana Costa (Suporte)", "suporte@oraculodigital.local", demoPassword, suporte, colaborador);
    }

    private void ensureDemoUser(String name, String email, String rawPassword, Department dept, Role role) {
        User user = userRepository.findByEmailIgnoreCase(email)
            .orElseGet(() -> userRepository.save(
                User.builder()
                    .name(name)
                    .email(email)
                    .passwordHash(passwordEncoder.encode(rawPassword))
                    .active(true)
                    .build()
            ));

        if (membershipRepository.findByUserIdAndDepartmentIdAndRoleId(user.getId(), dept.getId(), role.getId()).isEmpty()) {
            membershipRepository.save(
                Membership.builder().user(user).department(dept).role(role).active(true).build()
            );
        }
    }
}