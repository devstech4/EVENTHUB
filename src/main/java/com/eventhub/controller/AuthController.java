
package com.eventhub.controller;

import java.util.Optional;

import org.springframework.security.authentication.AnonymousAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.eventhub.dto.RegisterRequest;
import com.eventhub.entity.Role;
import com.eventhub.entity.User;
import com.eventhub.repository.UserRepository;
import com.eventhub.service.UserService;

import jakarta.validation.Valid;

@Controller
public class AuthController {

    private final UserService userService;
    private final UserRepository userRepository;

    public AuthController(
            UserService userService,
            UserRepository userRepository) {

        this.userService = userService;
        this.userRepository = userRepository;
    }

    // Show login page
    @GetMapping("/login")
    public String login() {
        return "auth/login";
    }

    // Show registration page
    @GetMapping("/register")
    public String showRegisterPage(Model model) {

        if (!model.containsAttribute("registerRequest")) {
            model.addAttribute("registerRequest", new RegisterRequest());
        }

        return "auth/register";
    }

    // Process registration
    @PostMapping("/register")
    public String registerUser(
            @Valid @ModelAttribute("registerRequest") RegisterRequest request,
            BindingResult bindingResult,
            Model model,
            RedirectAttributes redirectAttributes) {

        // Check form validation errors
        if (bindingResult.hasErrors()) {
            model.addAttribute("errorMessage",
                    "Please correct the registration details.");
            return "auth/register";
        }

        try {

            // Register new user
            userService.registerUser(request);

            redirectAttributes.addFlashAttribute(
                    "successMessage",
                    "Registration successful! Please log in."
            );

            return "redirect:/login";

        } catch (IllegalArgumentException exception) {

            model.addAttribute(
                    "errorMessage",
                    exception.getMessage()
            );

            return "auth/register";
        }
    }

    // Redirect user to the correct dashboard
    @GetMapping("/dashboard")
    public String dashboard(Authentication authentication) {

        // Check login status
        if (authentication == null
                || !authentication.isAuthenticated()
                || authentication instanceof AnonymousAuthenticationToken) {

            return "redirect:/login";
        }

        // Find logged-in user
        Optional<User> optionalUser =
                userRepository.findByEmail(authentication.getName());

        if (optionalUser.isEmpty()) {
            return "redirect:/login?error=true";
        }

        User user = optionalUser.get();

        // Check account status
        if (!user.isEnabled()) {
            return "redirect:/login?error=true";
        }

        Role role = user.getRole();

        // Admin dashboard
        if (role == Role.ADMIN) {
            return "redirect:/admin/dashboard";
        }

        // Organizer dashboard
        if (role == Role.ORGANIZER) {
            return "redirect:/organization/dashboard";
        }

        // Attendee dashboard
        if (role == Role.ATTENDEE) {
            return "redirect:/attendee/dashboard";
        }

        return "redirect:/login?error=true";
    }
}
