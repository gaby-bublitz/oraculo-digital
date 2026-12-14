package com.devs2blu.backend_java.auth.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.devs2blu.backend_java.auth.domain.Department;
import com.devs2blu.backend_java.auth.domain.Membership;
import com.devs2blu.backend_java.auth.domain.Role;
import com.devs2blu.backend_java.auth.domain.User;
import com.devs2blu.backend_java.auth.dto.request.AssignMembershipRequest;
import com.devs2blu.backend_java.auth.dto.request.CreateDepartmentRequest;
import com.devs2blu.backend_java.auth.dto.response.DepartmentResponse;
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
import org.springframework.web.server.ResponseStatusException;

@ExtendWith(MockitoExtension.class)
class RbacServiceTest {

    @Mock
    private DepartmentRepository departmentRepository;

    @Mock
    private RoleRepository roleRepository;

    @Mock
    private UserRepository userRepository;

    @Mock
    private MembershipRepository membershipRepository;

    @Mock
    private UserService userService;

    private RbacService rbacService;

    @BeforeEach
    void setUp() {
        rbacService = new RbacService(
            departmentRepository,
            roleRepository,
            userRepository,
            membershipRepository,
            userService
        );
    }

    @Test
    void createDepartmentSucceedsWhenNameIsUnique() {
        UUID deptId = UUID.randomUUID();
        when(departmentRepository.existsByNameIgnoreCase("Seguranca")).thenReturn(false);
        when(departmentRepository.save(any(Department.class))).thenReturn(
            Department.builder().id(deptId).name("Seguranca").active(true).build()
        );

        DepartmentResponse response = rbacService.createDepartment(new CreateDepartmentRequest(" Seguranca "));

        assertThat(response.id()).isEqualTo(deptId);
        assertThat(response.name()).isEqualTo("Seguranca");
        assertThat(response.active()).isTrue();
    }

    @Test
    void createDepartmentThrowsConflictWhenNameAlreadyExists() {
        when(departmentRepository.existsByNameIgnoreCase("Engenharia")).thenReturn(true);

        assertThatThrownBy(() -> rbacService.createDepartment(new CreateDepartmentRequest("Engenharia")))
            .isInstanceOf(ResponseStatusException.class)
            .extracting(ex -> ((ResponseStatusException) ex).getStatusCode())
            .isEqualTo(HttpStatus.CONFLICT);
    }

    @Test
    void assignMembershipReactivatesInactiveMembership() {
        UUID userId = UUID.randomUUID();
        UUID deptId = UUID.randomUUID();
        UUID roleId = UUID.randomUUID();

        User user = User.builder().id(userId).name("Gaby").email("gaby@email.com").active(true).build();
        Department dept = Department.builder().id(deptId).name("Engenharia").active(true).build();
        Role role = Role.builder().id(roleId).name("TECH_LEAD").build();
        Membership inactiveMembership = Membership.builder()
            .id(UUID.randomUUID())
            .user(user)
            .department(dept)
            .role(role)
            .active(false)
            .build();

        UserResponse expectedResponse = new UserResponse(
            userId, "Gaby", "gaby@email.com", true, OffsetDateTime.now(), List.of()
        );

        when(userRepository.findById(userId)).thenReturn(Optional.of(user));
        when(departmentRepository.findById(deptId)).thenReturn(Optional.of(dept));
        when(roleRepository.findById(roleId)).thenReturn(Optional.of(role));
        when(membershipRepository.findByUserIdAndDepartmentIdAndRoleId(userId, deptId, roleId))
            .thenReturn(Optional.of(inactiveMembership));
        when(userService.getUserProfile(userId)).thenReturn(expectedResponse);

        UserResponse result = rbacService.assignMembership(userId, new AssignMembershipRequest(deptId, roleId));

        assertThat(inactiveMembership.getActive()).isTrue();
        assertThat(result).isEqualTo(expectedResponse);
        verify(membershipRepository).save(inactiveMembership);
    }

    @Test
    void revokeMembershipMarksMembershipInactive() {
        UUID userId = UUID.randomUUID();
        UUID membershipId = UUID.randomUUID();
        User user = User.builder().id(userId).build();
        Membership membership = Membership.builder().id(membershipId).user(user).active(true).build();

        when(membershipRepository.findById(membershipId)).thenReturn(Optional.of(membership));

        rbacService.revokeMembership(userId, membershipId);

        assertThat(membership.getActive()).isFalse();
        verify(membershipRepository).save(membership);
    }
}