package com.eventhub.controller;

import java.security.Principal;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.eventhub.dto.EventRequest;
import com.eventhub.entity.Event;
import com.eventhub.entity.EventRegistration;
import com.eventhub.entity.EventStatus;
import com.eventhub.entity.Organization;
import com.eventhub.entity.RegistrationStatus;
import com.eventhub.entity.Role;
import com.eventhub.entity.User;
import com.eventhub.repository.EventRegistrationRepository;
import com.eventhub.repository.EventRepository;
import com.eventhub.repository.OrganizationRepository;
import com.eventhub.repository.UserRepository;
import com.eventhub.service.AdminActivityLogService;
import com.eventhub.service.AdminManagementService;
import com.eventhub.service.CustomUserDetailsService;
import com.eventhub.service.DashboardStatisticsService;
import com.eventhub.service.EventService;
import com.eventhub.service.RegistrationAnswerService;

@Controller
public class AdminController {

    private final UserRepository userRepository;
    private final OrganizationRepository organizationRepository;
    private final EventRepository eventRepository;
    private final EventRegistrationRepository registrationRepository;
    private final EventService eventService;
    private final DashboardStatisticsService dashboardStatisticsService;
    private final AdminManagementService adminManagementService;
    private final AdminActivityLogService activityLogService;
    private final RegistrationAnswerService answerService;
    private final CustomUserDetailsService userDetailsService;

    public AdminController(
            UserRepository userRepository,
            OrganizationRepository organizationRepository,
            EventRepository eventRepository,
            EventRegistrationRepository registrationRepository,
            EventService eventService,
            DashboardStatisticsService dashboardStatisticsService,
            AdminManagementService adminManagementService,
            AdminActivityLogService activityLogService,
            RegistrationAnswerService answerService,
            CustomUserDetailsService userDetailsService) {

        this.userRepository = userRepository;
        this.organizationRepository = organizationRepository;
        this.eventRepository = eventRepository;
        this.registrationRepository = registrationRepository;
        this.eventService = eventService;
        this.dashboardStatisticsService = dashboardStatisticsService;
        this.adminManagementService = adminManagementService;
        this.activityLogService = activityLogService;
        this.answerService = answerService;
        this.userDetailsService = userDetailsService;
    }

    // =====================================================
    // 1. ADMIN DASHBOARD
    // =====================================================

    @GetMapping("/admin/dashboard")
    public String showDashboard(Model model) {
        model.addAttribute("eventStatistics", dashboardStatisticsService.getEventStatistics());
        model.addAttribute("registrationStatistics",
                dashboardStatisticsService.getRegistrationStatistics());
        model.addAttribute("statistics", dashboardStatisticsService.getAllStatistics());
        model.addAttribute("totalUsers", userRepository.count());
        model.addAttribute("recentUsers", userRepository.findTop5ByOrderByCreatedAtDesc());
        model.addAttribute("recentEvents", eventRepository.findTop5ByOrderByCreatedAtDesc());
        model.addAttribute("recentLogs", activityLogService.getRecentLogs());
        return "admin/dashboard";
    }

    // =====================================================
    // 2. USER MANAGEMENT
    // =====================================================

    @GetMapping("/admin/users")
    public String showUsers(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String role,
            @RequestParam(defaultValue = "0") int page,
            Model model) {

        String cleanKeyword = (keyword != null && !keyword.isBlank()) ? keyword.trim() : null;
        Role roleFilter = parseRole(role);
        int safePage = Math.max(0, page);

        Page<User> usersPage = userRepository.searchUsers(
                cleanKeyword, roleFilter, PageRequest.of(safePage, 10));

        model.addAttribute("usersPage", usersPage);
        model.addAttribute("users", usersPage.getContent());
        model.addAttribute("totalUsers", userRepository.count());
        model.addAttribute("keyword", keyword);
        model.addAttribute("selectedRole", role);
        model.addAttribute("currentPage", safePage);
        model.addAttribute("totalPages", usersPage.getTotalPages());
        return "admin/users";
    }

    @GetMapping("/admin/users/{userId}")
    public String viewUserDetails(@PathVariable Long userId, Model model) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found."));
        model.addAttribute("user", user);
        model.addAttribute("organization",
                organizationRepository.findByUser_Id(userId).orElse(null));
        model.addAttribute("createdEvents",
                eventRepository.findByOrganizer_IdOrderByEventDateAsc(userId));
        model.addAttribute("registrations",
                registrationRepository.findByAttendee_IdOrderByRegisteredAtDesc(userId));
        return "admin/user-details";
    }

    @PostMapping("/admin/users/{userId}/deactivate")
    public String deactivateUser(
            @PathVariable Long userId,
            @RequestParam(required = false) String redirectTo,
            Principal principal,
            RedirectAttributes redirectAttributes) {
        try {
            adminManagementService.toggleUserEnabled(userId, false, principalName(principal));
            redirectAttributes.addFlashAttribute("successMessage", "User account deactivated.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return safeRedirect(redirectTo, "/admin/users");
    }

    @PostMapping("/admin/users/{userId}/activate")
    public String activateUser(
            @PathVariable Long userId,
            @RequestParam(required = false) String redirectTo,
            Principal principal,
            RedirectAttributes redirectAttributes) {
        try {
            adminManagementService.toggleUserEnabled(userId, true, principalName(principal));
            redirectAttributes.addFlashAttribute("successMessage", "User account activated.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return safeRedirect(redirectTo, "/admin/users");
    }

    @PostMapping("/admin/users/{userId}/delete")
    public String deleteUser(
            @PathVariable Long userId,
            @RequestParam(required = false) String redirectTo,
            Principal principal,
            RedirectAttributes redirectAttributes) {
        try {
            adminManagementService.deleteUserSafely(userId, principalName(principal));
            redirectAttributes.addFlashAttribute("successMessage", "Account deleted successfully.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return safeRedirect(redirectTo, "/admin/users");
    }

    // =====================================================
    // 3. ORGANIZER MANAGEMENT
    // =====================================================

    @GetMapping("/admin/organizers")
    public String showOrganizers(
            @RequestParam(required = false) String keyword,
            Model model) {

        List<User> allOrganizers = userRepository.findByRoleOrderByCreatedAtDesc(Role.ORGANIZER);
        Map<Long, Organization> orgProfiles = new LinkedHashMap<>();
        Map<Long, Long> eventCounts = new LinkedHashMap<>();

        String kw = (keyword != null && !keyword.isBlank()) ? keyword.trim().toLowerCase() : null;
        List<User> filtered = new java.util.ArrayList<>();
        for (User u : allOrganizers) {
            Organization org = organizationRepository.findByUser_Id(u.getId()).orElse(null);
            boolean matches = kw == null
                    || u.getFullName().toLowerCase().contains(kw)
                    || u.getEmail().toLowerCase().contains(kw)
                    || (org != null && org.getOrganizationName().toLowerCase().contains(kw));
            if (matches) {
                filtered.add(u);
                if (org != null) {
                    orgProfiles.put(u.getId(), org);
                }
                eventCounts.put(u.getId(), eventRepository.countByOrganizer_Id(u.getId()));
            }
        }

        model.addAttribute("organizers", filtered);
        model.addAttribute("orgProfiles", orgProfiles);
        model.addAttribute("eventCounts", eventCounts);
        model.addAttribute("keyword", keyword);
        return "admin/organizations";
    }

    @GetMapping("/admin/organizers/{userId}")
    public String viewOrganizerProfile(@PathVariable Long userId, Model model) {
        User organizer = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("Organizer not found."));
        model.addAttribute("organizer", organizer);
        model.addAttribute("organization",
                organizationRepository.findByUser_Id(userId).orElse(null));
        model.addAttribute("events",
                eventRepository.findByOrganizer_IdOrderByEventDateAsc(userId));
        return "admin/organizer-details";
    }

    // =====================================================
    // 4. ATTENDEE MANAGEMENT
    // =====================================================

    @GetMapping("/admin/attendees")
    public String showAttendees(
            @RequestParam(required = false) String keyword,
            Model model) {

        List<User> allAttendees = userRepository.findByRoleOrderByCreatedAtDesc(Role.ATTENDEE);
        String kw = (keyword != null && !keyword.isBlank()) ? keyword.trim().toLowerCase() : null;
        List<User> filtered = new java.util.ArrayList<>();
        Map<Long, Integer> regCounts = new LinkedHashMap<>();
        for (User u : allAttendees) {
            boolean matches = kw == null
                    || u.getFullName().toLowerCase().contains(kw)
                    || u.getEmail().toLowerCase().contains(kw);
            if (matches) {
                filtered.add(u);
                regCounts.put(u.getId(),
                        registrationRepository.findByAttendee_IdOrderByRegisteredAtDesc(u.getId()).size());
            }
        }

        model.addAttribute("attendees", filtered);
        model.addAttribute("regCounts", regCounts);
        model.addAttribute("keyword", keyword);
        return "admin/attendees";
    }

    @GetMapping("/admin/attendees/{userId}")
    public String viewAttendeeProfile(@PathVariable Long userId, Model model) {
        User attendee = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("Attendee not found."));
        model.addAttribute("attendee", attendee);
        model.addAttribute("registrations",
                registrationRepository.findByAttendee_IdOrderByRegisteredAtDesc(userId));
        return "admin/attendee-details";
    }

    // =====================================================
    // 5. EVENT MANAGEMENT
    // =====================================================

    @GetMapping("/admin/events")
    public String showEvents(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String status,
            Model model) {

        String cleanKeyword = (keyword != null && !keyword.isBlank()) ? keyword.trim() : null;
        EventStatus statusFilter = parseEventStatus(status);

        List<Event> events = eventRepository.searchAdminEvents(cleanKeyword, statusFilter);
        model.addAttribute("events", events);
        model.addAttribute("totalEvents", eventRepository.count());
        model.addAttribute("keyword", keyword);
        model.addAttribute("selectedStatus", status);
        return "admin/events";
    }

    @GetMapping("/admin/pending-events")
    public String pendingEvents(Model model) {
        model.addAttribute("events", eventService.getPendingEvents());
        return "admin/pending-events";
    }

    @GetMapping("/admin/events/{eventId}")
    public String viewAdminEventDetails(@PathVariable Long eventId, Model model) {
        Event event = eventService.getEventById(eventId);
        model.addAttribute("event", event);
        model.addAttribute("registrations",
                registrationRepository.findByEvent_IdOrderByRegisteredAtDesc(eventId));
        model.addAttribute("activeCount",
                registrationRepository.countByEvent_IdAndStatus(
                        eventId, RegistrationStatus.REGISTERED));
        return "admin/event-details";
    }

    @GetMapping("/admin/events/{eventId}/edit")
    public String editAdminEventPage(@PathVariable Long eventId, Model model) {
        Event event = eventService.getEventById(eventId);
        EventRequest req = new EventRequest();
        req.setTitle(event.getTitle());
        req.setDescription(event.getDescription());
        req.setCategory(event.getCategory());
        req.setLocation(event.getLocation());
        req.setEventDate(event.getEventDate().toString());
        req.setCapacity(event.getCapacity());
        req.setEventMode(event.getEventMode());
        model.addAttribute("event", event);
        model.addAttribute("eventRequest", req);
        return "admin/event-edit";
    }

    @PostMapping("/admin/events/{eventId}/edit")
    public String updateAdminEvent(
            @PathVariable Long eventId,
            @ModelAttribute("eventRequest") EventRequest request,
            Principal principal,
            RedirectAttributes redirectAttributes) {
        try {
            adminManagementService.updateEventAsAdmin(eventId, request, principalName(principal));
            redirectAttributes.addFlashAttribute("successMessage", "Event updated successfully.");
        } catch (Exception ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/admin/events/" + eventId;
    }

    @PostMapping("/admin/approve-event/{eventId}")
    public String approveEvent(
            @PathVariable Long eventId,
            @RequestParam(required = false) String redirectTo,
            Principal principal,
            RedirectAttributes redirectAttributes) {
        try {
            adminManagementService.approveEvent(eventId, principalName(principal));
            redirectAttributes.addFlashAttribute("successMessage", "Event approved successfully.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return safeRedirect(redirectTo, "/admin/events");
    }

    @PostMapping("/admin/reject-event/{eventId}")
    public String rejectEvent(
            @PathVariable Long eventId,
            @RequestParam(required = false) String reason,
            @RequestParam(required = false) String redirectTo,
            Principal principal,
            RedirectAttributes redirectAttributes) {
        try {
            adminManagementService.rejectEvent(eventId, reason, principalName(principal));
            redirectAttributes.addFlashAttribute("successMessage", "Event rejected.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return safeRedirect(redirectTo, "/admin/events");
    }

    @PostMapping("/admin/events/{eventId}/delete")
    public String deleteEvent(
            @PathVariable Long eventId,
            Principal principal,
            RedirectAttributes redirectAttributes) {
        try {
            adminManagementService.deleteEventAsAdmin(eventId, principalName(principal));
            redirectAttributes.addFlashAttribute("successMessage", "Event deleted successfully.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/admin/events";
    }

    // =====================================================
    // 6. REGISTRATION MANAGEMENT
    // =====================================================

    @GetMapping("/admin/registrations")
    public String showRegistrations(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) Long eventId,
            @RequestParam(required = false) String status,
            Model model) {

        String cleanKeyword = (keyword != null && !keyword.isBlank()) ? keyword.trim() : null;
        RegistrationStatus statusFilter = parseRegistrationStatus(status);

        List<EventRegistration> registrations = registrationRepository.searchAdminRegistrations(
                cleanKeyword, eventId, statusFilter);

        model.addAttribute("registrations", registrations);
        model.addAttribute("events", eventRepository.findAllByOrderByEventDateAsc());
        model.addAttribute("keyword", keyword);
        model.addAttribute("selectedEventId", eventId);
        model.addAttribute("selectedStatus", status);
        return "admin/registrations";
    }

    @GetMapping("/admin/registrations/{registrationId}")
    public String viewBookingDetails(@PathVariable Long registrationId, Model model) {
        EventRegistration registration = registrationRepository.findById(registrationId)
                .orElseThrow(() -> new IllegalArgumentException("Registration not found."));
        model.addAttribute("registration", registration);
        model.addAttribute("answers", answerService.getRegistrationAnswers(registrationId));
        return "admin/registration-details";
    }

    @PostMapping("/admin/registrations/{registrationId}/cancel")
    public String cancelRegistration(
            @PathVariable Long registrationId,
            @RequestParam(required = false) String redirectTo,
            Principal principal,
            RedirectAttributes redirectAttributes) {
        try {
            adminManagementService.cancelRegistrationAsAdmin(
                    registrationId, principalName(principal));
            redirectAttributes.addFlashAttribute(
                    "successMessage", "Registration cancelled successfully.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return safeRedirect(redirectTo, "/admin/registrations");
    }

    // =====================================================
    // 8. ACTIVITY LOGS
    // =====================================================

    @GetMapping("/admin/logs")
    public String showActivityLogs(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String actionType,
            Model model) {

        model.addAttribute("logs", activityLogService.searchLogs(keyword, actionType));
        model.addAttribute("actionTypes", activityLogService.getActionTypes());
        model.addAttribute("keyword", keyword);
        model.addAttribute("selectedActionType", actionType);
        return "admin/activity-logs";
    }

    // =====================================================
    // 9. ADMIN PROFILE
    // =====================================================

    @GetMapping("/admin/profile")
    public String showAdminProfile(Principal principal, Model model) {
        User admin = userRepository.findByEmail(principal.getName())
                .orElseThrow(() -> new IllegalArgumentException("Admin account not found."));
        model.addAttribute("admin", admin);
        return "admin/profile";
    }

    @PostMapping("/admin/profile/update")
    public String updateAdminProfile(
            @RequestParam String fullName,
            @RequestParam String email,
            Principal principal,
            RedirectAttributes redirectAttributes) {
        try {
            String previousEmail = principal.getName();
            User updated = adminManagementService.updateAdminProfile(
                    previousEmail, fullName, email);

            // Refresh SecurityContext principal if the admin changed their email
            if (!previousEmail.equalsIgnoreCase(updated.getEmail())) {
                UserDetails refreshed = userDetailsService.loadUserByUsername(updated.getEmail());
                Authentication newAuth = new UsernamePasswordAuthenticationToken(
                        refreshed, refreshed.getPassword(), refreshed.getAuthorities());
                SecurityContextHolder.getContext().setAuthentication(newAuth);
            }

            redirectAttributes.addFlashAttribute(
                    "successMessage", "Admin profile updated successfully.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/admin/profile";
    }

    @PostMapping("/admin/profile/password")
    public String changeAdminPassword(
            @RequestParam String currentPassword,
            @RequestParam String newPassword,
            @RequestParam String confirmPassword,
            Principal principal,
            RedirectAttributes redirectAttributes) {
        try {
            adminManagementService.changeAdminPassword(
                    principal.getName(), currentPassword, newPassword, confirmPassword);
            redirectAttributes.addFlashAttribute(
                    "successMessage", "Password changed successfully.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/admin/profile";
    }

    // =====================================================
    // HELPERS
    // =====================================================

    private String principalName(Principal principal) {
        return principal != null ? principal.getName() : "admin";
    }

    private String safeRedirect(String redirectTo, String fallback) {
        if (redirectTo != null && redirectTo.startsWith("/admin/")) {
            return "redirect:" + redirectTo;
        }
        return "redirect:" + fallback;
    }

    private Role parseRole(String role) {
        if (role == null || role.isBlank()) {
            return null;
        }
        try {
            return Role.valueOf(role.trim().toUpperCase());
        } catch (IllegalArgumentException ex) {
            return null;
        }
    }

    private EventStatus parseEventStatus(String status) {
        if (status == null || status.isBlank()) {
            return null;
        }
        try {
            return EventStatus.valueOf(status.trim().toUpperCase());
        } catch (IllegalArgumentException ex) {
            return null;
        }
    }

    private RegistrationStatus parseRegistrationStatus(String status) {
        if (status == null || status.isBlank()) {
            return null;
        }
        try {
            return RegistrationStatus.valueOf(status.trim().toUpperCase());
        } catch (IllegalArgumentException ex) {
            return null;
        }
    }
}
