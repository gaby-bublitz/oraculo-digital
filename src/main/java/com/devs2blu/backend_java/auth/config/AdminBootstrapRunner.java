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
import java.util.regex.Pattern;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
@ConditionalOnProperty(name = "security.bootstrap-admin.enabled", havingValue = "true")
public class AdminBootstrapRunner implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(AdminBootstrapRunner.class);
    private static final UUID DEFAULT_DEPT_ID = UUID.fromString("11111111-1111-4111-8111-111111111101");
    private static final UUID ADMIN_ROLE_ID = UUID.fromString("22222222-2222-4222-8222-222222222201");
    private static final Pattern STRONG_PASSWORD_PATTERN =
        Pattern.compile("^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[^A-Za-z0-9]).{12,}$");

    private final UserRepository userRepository;
    private final DepartmentRepository departmentRepository;
    private final RoleRepository roleRepository;
    private final MembershipRepository membershipRepository;
    private final PasswordEncoder passwordEncoder;
    private final String adminEmail;
    private final String adminPassword;

    public AdminBootstrapRunner(
        UserRepository userRepository,
        DepartmentRepository departmentRepository,
        RoleRepository roleRepository,
        MembershipRepository membershipRepository,
        PasswordEncoder passwordEncoder,
        @Value("${security.bootstrap-admin.email:admin@oraculodigital.local}") String adminEmail,
        @Value("${security.bootstrap-admin.password}") String adminPassword
    ) {
        validateAdminPassword(adminPassword);
        this.userRepository = userRepository;
        this.departmentRepository = departmentRepository;
        this.roleRepository = roleRepository;
        this.membershipRepository = membershipRepository;
        this.passwordEncoder = passwordEncoder;
        this.adminEmail = adminEmail;
        this.adminPassword = adminPassword;
    }

    static void validateAdminPassword(String password) {
        if (password == null || password.isBlank()) {
            throw new IllegalStateException(
                "BOOTSTRAP_ADMIN_PASSWORD deve ser informada quando BOOTSTRAP_ADMIN_ENABLED=true."
            );
        }
        if (!STRONG_PASSWORD_PATTERN.matcher(password).matches()) {
            throw new IllegalStateException(
                "BOOTSTRAP_ADMIN_PASSWORD deve ter no minimo 12 caracteres, com maiuscula, minuscula, numero e simbolo."
            );
        }
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        String normalizedEmail = adminEmail.trim().toLowerCase();
        if (userRepository.existsByEmailIgnoreCase(normalizedEmail)) {
            return;
        }

        Department department = departmentRepository.findById(DEFAULT_DEPT_ID).orElse(null);
        Role adminRole = roleRepository.findById(ADMIN_ROLE_ID).orElse(null);
        if (department == null || adminRole == null) {
            log.warn("Departamento ou papel ADMIN nao encontrado; bootstrap de admin ignorado.");
            return;
        }

        User admin = User.builder()
            .name("Administrador Oraculo")
            .email(normalizedEmail)
            .passwordHash(passwordEncoder.encode(adminPassword))
            .active(true)
            .build();
        admin = userRepository.save(admin);

        Membership membership = Membership.builder()
            .user(admin)
            .department(department)
            .role(adminRole)
            .active(true)
            .build();
        membershipRepository.save(membership);

        log.info("Usuario administrador inicial criado com sucesso para o ambiente.");
    }
}