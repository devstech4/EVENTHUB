
package com.eventhub.controller;

import java.security.Principal;
import java.util.Map;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.eventhub.entity.User;
import com.eventhub.repository.UserRepository;
import com.eventhub.repository.EventRepository;
import com.eventhub.service.EventService;
import com.eventhub.service.DashboardStatisticsService;

@Controller
public class AdminController {

    private final UserRepository userRepository;
    private final EventRepository eventRepository;
    private final EventService eventService;
    private final DashboardStatisticsService dashboardStatisticsService;

    public AdminController(
            UserRepository userRepository,
            EventRepository eventRepository,
            EventService eventService,
            DashboardStatisticsService dashboardStatisticsService) {

        this.userRepository = userRepository;
        this.eventRepository = eventRepository;
        this.eventService = eventService;
        this.dashboardStatisticsService = dashboardStatisticsService;
    }

    // Admin dashboard with live statistics
    @GetMapping("/admin/dashboard")
    public String showDashboard(Model model) {

        Map<String, Long> eventStatistics =
                dashboardStatisticsService.getEventStatistics();

        Map<String, Long> registrationStatistics =
                dashboardStatisticsService.getRegistrationStatistics();

        model.addAttribute("eventStatistics", eventStatistics);
        model.addAttribute("registrationStatistics", registrationStatistics);

        model.addAttribute(
                "statistics",
                dashboardStatisticsService.getAllStatistics()
        );

        model.addAttribute("totalUsers", userRepository.count());

        return "admin/dashboard";
    }

    // View all users
    @GetMapping("/admin/users")
    public String showUsers(Model model) {

        model.addAttribute("users", userRepository.findAll());
        model.addAttribute("totalUsers", userRepository.count());

        return "admin/users";
    }

    // View all events
    @GetMapping("/admin/events")
    public String showEvents(Model model) {

        model.addAttribute(
                "events",
                eventRepository.findAllByOrderByEventDateAsc()
        );

        model.addAttribute(
                "totalEvents",
                eventRepository.count()
        );

        return "admin/events";
    }

    // View pending events
    @GetMapping("/admin/pending-events")
    public String pendingEvents(Model model) {

        model.addAttribute(
                "events",
                eventService.getPendingEvents()
        );

        return "admin/pending-events";
    }

    // Approve event
    @PostMapping("/admin/approve-event/{eventId}")
    public String approveEvent(
            @PathVariable Long eventId,
            RedirectAttributes redirectAttributes) {

        try {

            eventService.approveEvent(eventId);

            redirectAttributes.addFlashAttribute(
                    "successMessage",
                    "Event approved successfully."
            );

        } catch (IllegalArgumentException exception) {

            redirectAttributes.addFlashAttribute(
                    "errorMessage",
                    exception.getMessage()
            );
        }

        return "redirect:/admin/pending-events";
    }

    // Reject event
    @PostMapping("/admin/reject-event/{eventId}")
    public String rejectEvent(
            @PathVariable Long eventId,
            RedirectAttributes redirectAttributes) {

        try {

            eventService.rejectEvent(eventId);

            redirectAttributes.addFlashAttribute(
                    "successMessage",
                    "Event rejected successfully."
            );

        } catch (IllegalArgumentException exception) {

            redirectAttributes.addFlashAttribute(
                    "errorMessage",
                    exception.getMessage()
            );
        }

        return "redirect:/admin/pending-events";
    }

    // Deactivate user
    @PostMapping("/admin/users/{userId}/deactivate")
    public String deactivateUser(
            @PathVariable Long userId,
            Principal principal,
            RedirectAttributes redirectAttributes) {

        User user = userRepository.findById(userId)
                .orElseThrow(() ->
                        new IllegalArgumentException("User not found")
                );

        if (user.getRole().name().equals("ADMIN")) {

            redirectAttributes.addFlashAttribute(
                    "errorMessage",
                    "Administrator accounts cannot be deactivated here."
            );

            return "redirect:/admin/users";
        }

        if (principal != null
                && user.getEmail().equals(principal.getName())) {

            redirectAttributes.addFlashAttribute(
                    "errorMessage",
                    "You cannot deactivate your own account."
            );

            return "redirect:/admin/users";
        }

        user.setEnabled(false);
        userRepository.save(user);

        redirectAttributes.addFlashAttribute(
                "successMessage",
                "User account deactivated successfully."
        );

        return "redirect:/admin/users";
    }

    // Activate user
    @PostMapping("/admin/users/{userId}/activate")
    public String activateUser(
            @PathVariable Long userId,
            RedirectAttributes redirectAttributes) {

        User user = userRepository.findById(userId)
                .orElseThrow(() ->
                        new IllegalArgumentException("User not found")
                );

        user.setEnabled(true);
        userRepository.save(user);

        redirectAttributes.addFlashAttribute(
                "successMessage",
                "User account activated successfully."
        );

        return "redirect:/admin/users";
    }
}
