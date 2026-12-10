package com.devs2blu.backend_java.auth.service;

import com.devs2blu.backend_java.auth.domain.*;
import com.devs2blu.backend_java.auth.dto.request.AssignMembershipRequest;
import com.devs2blu.backend_java.auth.dto.request.CreateDepartmentRequest;
import com.devs2blu.backend_java.auth.dto.response.DepartmentResponse;
import com.devs2blu.backend_java.auth.dto.response.RoleResponse;
import com.devs2blu.backend_java.auth.dto.response.UserResponse;
import com.devs2blu.backend_java.auth.repository.*;
import java.util.List;
import java.util.UUID;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class RbacService {

    private final DepartmentRepository departmentRepository;
    private final RoleRepository roleRepository;
    private final UserRepository userRepository;
    private final MembershipRepository membershipRepository;
    private final UserService userService;

    public RbacService(
        DepartmentRepository departmentRepository,
        RoleRepository roleRepository,
        UserRepository userRepository,
        MembershipRepository membershipRepository,
        UserService userService
    ) {
        this.departmentRepository = departmentRepository;
        this.roleRepository = roleRepository;
        this.userRepository = userRepository;
        this.membershipRepository = membershipRepository;
        this.userService = userService;
    }

    @Transactional(readOnly = true)
    public List<DepartmentResponse> listActiveDepartments() {
        return departmentRepository.findByActiveTrueOrderByNameAsc().stream()
            .map(d -> new DepartmentResponse(d.getId(), d.getName(), Boolean.TRUE.equals(d.getActive())))
            .toList();
    }

    @Transactional
    public DepartmentResponse createDepartment(CreateDepartmentRequest request) {
        String normalizedName = request.name().trim();
        if (departmentRepository.existsByNameIgnoreCase(normalizedName)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Departamento ja cadastrado.");
        }

        Department saved = departmentRepository.save(
            Department.builder()
                .name(normalizedName)
                .active(true)
                .build()
        );
        return new DepartmentResponse(saved.getId(), saved.getName(), Boolean.TRUE.equals(saved.getActive()));
    }

    @Transactional(readOnly = true)
    public List<RoleResponse> listRoles() {
        return roleRepository.findAll(Sort.by(Sort.Direction.ASC, "name")).stream()
            .map(r -> new RoleResponse(r.getId(), r.getName(), r.getDescription()))
            .toList();
    }

    @Transactional
    public UserResponse assignMembership(UUID userId, AssignMembershipRequest request) {
        User user = userRepository.findById(userId)
            .filter(u -> Boolean.TRUE.equals(u.getActive()))
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuario nao encontrado ou inativo."));

        Department department = departmentRepository.findById(request.departmentId())
            .filter(d -> Boolean.TRUE.equals(d.getActive()))
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "Departamento invalido ou inativo."));

        Role role = roleRepository.findById(request.roleId())
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "Papel invalido."));

        var existing = membershipRepository.findByUserIdAndDepartmentIdAndRoleId(
            user.getId(), department.getId(), role.getId()
        );

        if (existing.isPresent()) {
            Membership membership = existing.get();
            if (Boolean.TRUE.equals(membership.getActive())) {
                throw new ResponseStatusException(HttpStatus.CONFLICT, "Usuario ja possui este vinculo ativo.");
            }
            membership.setActive(true);
            membershipRepository.save(membership);
        } else {
            membershipRepository.save(
                Membership.builder()
                    .user(user)
                    .department(department)
                    .role(role)
                    .active(true)
                    .build()
            );
        }

        return userService.getUserProfile(user.getId());
    }

    @Transactional
    public void revokeMembership(UUID userId, UUID membershipId) {
        Membership membership = membershipRepository.findById(membershipId)
            .filter(m -> m.getUser().getId().equals(userId))
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Vinculo nao encontrado para este usuario."));

        membership.setActive(false);
        membershipRepository.save(membership);
    }
}