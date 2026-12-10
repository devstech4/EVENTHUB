package com.eventhub.controller;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.eventhub.entity.Event;
import com.eventhub.entity.EventRegistration;
import com.eventhub.entity.Organization;
import com.eventhub.entity.User;
import com.eventhub.repository.EventRegistrationRepository;
import com.eventhub.repository.EventRepository;
import com.eventhub.repository.OrganizationRepository;
import com.eventhub.repository.UserRepository;
import com.eventhub.service.FileStorageService;
import com.eventhub.service.OrganizationService;
import com.eventhub.service.OrganizerStatisticsService;

@Controller
public class OrganizationController {

    private final OrganizationService organizationService;
    private final UserRepository userRepository;
    private final OrganizationRepository organizationRepository;
    private final EventRepository eventRepository;
    private final EventRegistrationRepository registrationRepository;
    private final OrganizerStatisticsService organizerStatisticsService;
    private final FileStorageService fileStorageService;

    public OrganizationController(
            OrganizationService organizationService,
            UserRepository userRepository,
            OrganizationRepository organizationRepository,
            EventRepository eventRepository,
            EventRegistrationRepository registrationRepository,
            OrganizerStatisticsService organizerStatisticsService,
            FileStorageService fileStorageService) {

        this.organizationService = organizationService;
        this.userRepository = userRepository;
        this.organizationRepository = organizationRepository;
        this.eventRepository = eventRepository;
        this.registrationRepository = registrationRepository;
        this.organizerStatisticsService = organizerStatisticsService;
        this.fileStorageService = fileStorageService;
    }

    /** Displays the organization registration page. */
    @GetMapping("/organization/register")
    public String showRegisterPage() {
        return "organization/organization-register";
    }

    /** Processes organization registration including optional logo upload. */
    @PostMapping("/organization/register")
    public String registerOrganization(
            @RequestParam String fullName,
            @RequestParam String email,
            @RequestParam String password,
            @RequestParam String organizationName,
            @RequestParam(required = false) String phone,
            @RequestParam(required = false) String website,
            @RequestParam(required = false) String address,
            @RequestParam(required = false) String description,
            @RequestParam(value = "logoFile", required = false) MultipartFile logoFile,
            Model model,
            RedirectAttributes redirectAttributes) {

        try {
            String logoUrl = fileStorageService.saveImage(logoFile, "logos");

            organizationService.registerOrganization(
                    fullName,
                    email,
                    password,
                    organizationName,
                    phone,
                    website,
                    address,
                    description,
                    logoUrl
            );

            redirectAttributes.addFlashAttribute(
                    "successMessage",
                    "Organization registered successfully! Please login."
            );

            return "redirect:/login";

        } catch (Exception exception) {
            model.addAttribute("fullName", fullName);
            model.addAttribute("email", email);
            model.addAttribute("organizationName", organizationName);
            model.addAttribute("phone", phone);
            model.addAttribute("website", website);
            model.addAttribute("address", address);
            model.addAttribute("description", description);
            model.addAttribute(
                    "errorMessage",
                    "Registration failed: " + exception.getMessage()
            );

            return "organization/organization-register";
        }
    }

    /** Displays the organizer dashboard with stats, upcoming/past events, and recent registrations. */
    @GetMapping("/organization/dashboard")
    public String showDashboard(
            Authentication authentication,
            Model model) {

        if (authentication == null
                || !authentication.isAuthenticated()
                || "anonymousUser".equals(authentication.getPrincipal())) {

            return "redirect:/login";
        }

        User organizer = userRepository
                .findByEmail(authentication.getName())
                .orElseThrow(() ->
                        new IllegalArgumentException("Organizer account not found."));

        Organization organization = organizationRepository
                .findByUser_Id(organizer.getId())
                .orElse(null);

        Map<String, Long> statistics =
                organizerStatisticsService.getStatistics(organizer.getId());

        LocalDateTime now = LocalDateTime.now();
        List<Event> upcomingEvents = eventRepository
                .findByOrganizer_IdAndEventDateGreaterThanEqualOrderByEventDateAsc(
                        organizer.getId(), now);
        List<Event> pastEvents = eventRepository
                .findByOrganizer_IdAndEventDateLessThanOrderByEventDateDesc(
                        organizer.getId(), now);
        List<EventRegistration> recentRegistrations = registrationRepository
                .findTop10ByEvent_Organizer_IdOrderByRegisteredAtDesc(
                        organizer.getId());

        model.addAttribute("statistics", statistics);
        model.addAttribute("organizer", organizer);
        model.addAttribute("organization", organization);
        model.addAttribute("upcomingEvents", upcomingEvents);
        model.addAttribute("pastEvents", pastEvents);
        model.addAttribute("recentRegistrations", recentRegistrations);

        return "organization/dashboard";
    }
}
