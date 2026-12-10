
package com.eventhub.service;

import java.util.Locale;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.eventhub.dto.RegisterRequest;
import com.eventhub.entity.Role;
import com.eventhub.entity.User;
import com.eventhub.repository.UserRepository;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public AuthService(
            UserRepository userRepository,
            PasswordEncoder passwordEncoder) {

        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public User registerUser(RegisterRequest request) {

        // Validate request
        if (request == null) {
            throw new IllegalArgumentException(
                    "Registration details are required.");
        }

        // Normalize email
        String email = request.getEmail()
                .trim()
                .toLowerCase(Locale.ROOT);

        // Check duplicate email
        if (userRepository.existsByEmail(email)) {
            throw new IllegalArgumentException(
                    "An account with this email already exists.");
        }

        // Validate role
        Role role;

        try {
            role = Role.valueOf(
                    request.getRole().trim().toUpperCase(Locale.ROOT));
        } catch (Exception exception) {
            throw new IllegalArgumentException(
                    "Invalid account role.");
        }

        // Prevent public ADMIN registration
        if (role == Role.ADMIN) {
            throw new IllegalArgumentException(
                    "Admin registration is not allowed.");
        }

        if (role != Role.ATTENDEE && role != Role.ORGANIZER) {
            throw new IllegalArgumentException(
                    "Only attendees and organizers can register.");
        }

        // Create user
        User user = new User();

        user.setFullName(request.getFullName().trim());
        user.setEmail(email);

        // Encrypt password
        user.setPassword(
                passwordEncoder.encode(request.getPassword()));

        user.setRole(role);
        user.setEnabled(true);

        // Save user
        return userRepository.save(user);
    }
}
