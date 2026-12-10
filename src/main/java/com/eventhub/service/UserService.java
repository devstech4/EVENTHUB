
package com.eventhub.service;

import java.util.Locale;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.eventhub.dto.RegisterRequest;
import com.eventhub.entity.Role;
import com.eventhub.entity.User;
import com.eventhub.repository.UserRepository;

@Service
public class UserService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public UserService(UserRepository userRepository,
                       PasswordEncoder passwordEncoder) {

        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public void registerUser(RegisterRequest request) {

        // Check registration request
        if (request == null) {
            throw new IllegalArgumentException(
                    "Registration details are required.");
        }

        // Validate full name
        if (request.getFullName() == null
                || request.getFullName().trim().isEmpty()) {

            throw new IllegalArgumentException(
                    "Full name is required.");
        }

        String fullName = request.getFullName().trim();

        if (fullName.length() > 150) {
            throw new IllegalArgumentException(
                    "Full name cannot exceed 150 characters.");
        }

        // Validate email
        if (request.getEmail() == null
                || request.getEmail().trim().isEmpty()) {

            throw new IllegalArgumentException(
                    "Email is required.");
        }

        String email = request.getEmail()
                .trim()
                .toLowerCase(Locale.ROOT);

        if (email.length() > 150) {
            throw new IllegalArgumentException(
                    "Email cannot exceed 150 characters.");
        }

        // Validate password
        String password = request.getPassword();

        if (password == null || password.length() < 8) {
            throw new IllegalArgumentException(
                    "Password must contain at least 8 characters.");
        }

        if (password.length() > 72) {
            throw new IllegalArgumentException(
                    "Password cannot exceed 72 characters.");
        }

        // Validate account type
        if (request.getRole() == null
                || request.getRole().trim().isEmpty()) {

            throw new IllegalArgumentException(
                    "Account type is required.");
        }

        Role role;

        try {
            role = Role.valueOf(
                    request.getRole().trim().toUpperCase(Locale.ROOT)
            );

        } catch (IllegalArgumentException exception) {

            throw new IllegalArgumentException(
                    "Invalid account type.");
        }

        // Public registration cannot create ADMIN accounts
        if (role == Role.ADMIN) {
            throw new IllegalArgumentException(
                    "Invalid account type.");
        }

        // Check duplicate email
        if (userRepository.existsByEmail(email)) {
            throw new IllegalArgumentException(
                    "This email is already registered.");
        }

        // Create user
        User user = new User();

        user.setFullName(fullName);
        user.setEmail(email);

        // Encrypt password using BCrypt
        user.setPassword(passwordEncoder.encode(password));

        user.setRole(role);
        user.setEnabled(true);

        // Save user
        try {

            userRepository.saveAndFlush(user);

        } catch (DataIntegrityViolationException exception) {

            throw new IllegalArgumentException(
                    "Unable to create account. The email may already be registered "
                    + "or the registration data violates a database constraint."
            );
        }
    }
}
