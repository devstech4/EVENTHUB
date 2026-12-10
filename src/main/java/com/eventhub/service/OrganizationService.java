
package com.eventhub.service;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;


import com.eventhub.entity.User;
import com.eventhub.entity.Organization;
import com.eventhub.entity.Role;
import com.eventhub.repository.OrganizationRepository;
import com.eventhub.repository.UserRepository;

@Service
public class OrganizationService {

    private final UserRepository userRepository;
    private final OrganizationRepository organizationRepository;
    private final PasswordEncoder passwordEncoder;

    public OrganizationService(
            UserRepository userRepository,
            OrganizationRepository organizationRepository,
            PasswordEncoder passwordEncoder) {

        this.userRepository = userRepository;
        this.organizationRepository = organizationRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public void registerOrganization(
            String fullName,
            String email,
            String password,
            String organizationName,
            String phone,
            String website,
            String address,
            String description,
            String logoUrl) {

        // Validate required fields
        if (fullName == null || fullName.trim().isEmpty()) {
            throw new IllegalArgumentException("Full name is required.");
        }

        if (email == null || email.trim().isEmpty()) {
            throw new IllegalArgumentException("Email is required.");
        }

        if (password == null || password.length() < 8) {
            throw new IllegalArgumentException(
                    "Password must contain at least 8 characters.");
        }

        if (organizationName == null || organizationName.trim().isEmpty()) {
            throw new IllegalArgumentException(
                    "Organization name is required.");
        }

        // Normalize email
        String normalizedEmail = email.trim().toLowerCase();

        // Check duplicate email
        if (userRepository.existsByEmail(normalizedEmail)) {
            throw new IllegalArgumentException(
                    "An account with this email already exists.");
        }

        // Create User
        User user = new User();

        user.setFullName(fullName.trim());
        user.setEmail(normalizedEmail);
        user.setPassword(passwordEncoder.encode(password));
        user.setRole(Role.ORGANIZER);
        user.setEnabled(true);

        // Save User first
        User savedUser = userRepository.save(user);

        // Create Organization profile
        Organization organization = new Organization();

        organization.setOrganizationName(organizationName.trim());
        organization.setPhone(phone != null ? phone.trim() : null);
        organization.setWebsite(website != null ? website.trim() : null);
        organization.setAddress(address != null ? address.trim() : null);
        organization.setDescription(
                description != null && !description.isBlank()
                        ? description.trim()
                        : null);
        organization.setLogoUrl(logoUrl);
        organization.setUser(savedUser);

        // Save Organization
        organizationRepository.save(organization);
    }
}
