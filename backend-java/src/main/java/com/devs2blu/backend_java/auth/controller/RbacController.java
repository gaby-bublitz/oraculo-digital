package com.devs2blu.backend_java.auth.controller;

import com.devs2blu.backend_java.auth.dto.request.AssignMembershipRequest;
import com.devs2blu.backend_java.auth.dto.request.CreateDepartmentRequest;
import com.devs2blu.backend_java.auth.dto.response.DepartmentResponse;
import com.devs2blu.backend_java.auth.dto.response.RoleResponse;
import com.devs2blu.backend_java.auth.dto.response.UserResponse;
import com.devs2blu.backend_java.auth.service.RbacService;
import jakarta.validation.Valid;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class RbacController {

    private final RbacService rbacService;

    public RbacController(RbacService rbacService) {
        this.rbacService = rbacService;
    }

    @GetMapping("/departments")
    public ResponseEntity<List<DepartmentResponse>> listDepartments() {
        return ResponseEntity.ok(rbacService.listActiveDepartments());
    }

    @PostMapping("/departments")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<DepartmentResponse> createDepartment(@Valid @RequestBody CreateDepartmentRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(rbacService.createDepartment(request));
    }

    @GetMapping("/roles")
    public ResponseEntity<List<RoleResponse>> listRoles() {
        return ResponseEntity.ok(rbacService.listRoles());
    }

    @PostMapping("/users/{userId}/memberships")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<UserResponse> assignMembership(
        @PathVariable UUID userId,
        @Valid @RequestBody AssignMembershipRequest request
    ) {
        return ResponseEntity.status(HttpStatus.CREATED).body(rbacService.assignMembership(userId, request));
    }

    @DeleteMapping("/users/{userId}/memberships/{membershipId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> revokeMembership(
        @PathVariable UUID userId,
        @PathVariable UUID membershipId
    ) {
        rbacService.revokeMembership(userId, membershipId);
        return ResponseEntity.noContent().build();
    }
}