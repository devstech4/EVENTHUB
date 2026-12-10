package com.eventhub.controller;

import java.time.LocalDateTime;
import java.util.List;

import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.eventhub.dto.EventRequest;
import com.eventhub.entity.Event;
import com.eventhub.entity.RegistrationStatus;
import com.eventhub.entity.TicketCategory;
import com.eventhub.entity.User;
import com.eventhub.repository.EventRegistrationRepository;
import com.eventhub.repository.UserRepository;
import com.eventhub.service.EventFormFieldService;
import com.eventhub.service.EventService;
import com.eventhub.service.FileStorageService;
import com.eventhub.service.LandingPageService;
import com.eventhub.service.TicketCategoryService;

import jakarta.validation.Valid;

@Controller
public class EventController {

    private final EventService eventService;
    private final UserRepository userRepository;
    private final LandingPageService landingPageService;
    private final TicketCategoryService ticketCategoryService;
    private final EventFormFieldService formFieldService;
    private final EventRegistrationRepository registrationRepository;
    private final FileStorageService fileStorageService;

    public EventController(
            EventService eventService,
            UserRepository userRepository,
            LandingPageService landingPageService,
            TicketCategoryService ticketCategoryService,
            EventFormFieldService formFieldService,
            EventRegistrationRepository registrationRepository,
            FileStorageService fileStorageService) {

        this.eventService = eventService;
        this.userRepository = userRepository;
        this.landingPageService = landingPageService;
        this.ticketCategoryService = ticketCategoryService;
        this.formFieldService = formFieldService;
        this.registrationRepository = registrationRepository;
        this.fileStorageService = fileStorageService;
    }

    @GetMapping("/events")
    public String listEvents(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String location,
            @RequestParam(defaultValue = "earliest") String sortBy,
            Model model) {

        model.addAttribute("events",
                eventService.searchEvents(keyword, category, location, sortBy));
        model.addAttribute("categories", eventService.getEventCategories());
        model.addAttribute("keyword", keyword);
        model.addAttribute("selectedCategory", category);
        model.addAttribute("location", location);
        model.addAttribute("sortBy", sortBy);

        return "events/event-list";
    }

    @GetMapping("/events/{id}")
    public String eventDetails(@PathVariable Long id, Model model) {
        model.addAttribute("event", eventService.getEventById(id));
        return "events/event-details";
    }

    @GetMapping({"/event/{slug}", "/events/page/{slug}"})
    public String viewPublishedEventBySlug(@PathVariable String slug, Model model) {
        Event event = eventService.getPublishedLandingPageBySlug(slug);
        populatePublicLandingModel(event, model);
        return "events/public-event";
    }

    @GetMapping("/events/{id}/page")
    public String viewPublicLandingPage(@PathVariable Long id, Model model) {
        Event event = eventService.getPublishedLandingPage(id);
        populatePublicLandingModel(event, model);
        return "events/public-event";
    }

    private void populatePublicLandingModel(Event event, Model model) {
        Long eventId = event.getId();
        List<TicketCategory> tickets = ticketCategoryService.getActiveEventTickets(eventId);
        long usedSeats = registrationRepository.countByEvent_IdAndStatus(
                eventId, RegistrationStatus.REGISTERED);
        long totalRemainingSeats = Math.max(0L, event.getCapacity() - usedSeats);

        boolean registrationOpen = true;
        String closedReason = null;
        LocalDateTime now = LocalDateTime.now();
        if (event.isRegistrationsClosed()) {
            registrationOpen = false;
            closedReason = "Registrations have been closed by the organizer.";
        } else if (event.getRegistrationStartDate() != null
                && now.isBefore(event.getRegistrationStartDate())) {
            registrationOpen = false;
            closedReason = "Registrations open on " + event.getRegistrationStartDate() + ".";
        } else if (event.getRegistrationEndDate() != null
                && now.isAfter(event.getRegistrationEndDate())) {
            registrationOpen = false;
            closedReason = "Registration deadline has passed.";
        } else if (totalRemainingSeats <= 0) {
            registrationOpen = false;
            closedReason = "All seats for this event are full.";
        }

        model.addAttribute("event", event);
        model.addAttribute("sections", landingPageService.getVisibleSections(eventId));
        model.addAttribute("tickets", tickets);
        model.addAttribute("remainingMap",
                ticketCategoryService.getRemainingSeatsByCategory(eventId));
        model.addAttribute("fields", formFieldService.getEventFields(eventId));
        model.addAttribute("totalRemainingSeats", totalRemainingSeats);
        model.addAttribute("registrationOpen", registrationOpen);
        model.addAttribute("closedReason", closedReason);
        model.addAttribute("previewMode", false);
    }

    @GetMapping("/organization/create-event")
    public String createEventPage(Model model) {
        model.addAttribute("eventRequest", new EventRequest());
        return "events/create-event";
    }

    @PostMapping("/organization/create-event")
    public String createEvent(
            @Valid @ModelAttribute("eventRequest") EventRequest request,
            BindingResult result,
            @RequestParam(value = "bannerFile", required = false) MultipartFile bannerFile,
            @RequestParam(value = "logoFile", required = false) MultipartFile logoFile,
            Authentication authentication,
            Model model,
            RedirectAttributes redirectAttributes) {

        if (result.hasErrors()) {
            return "events/create-event";
        }

        try {
            User organizer = getCurrentUser(authentication);
            String bannerUrl = fileStorageService.saveImage(bannerFile, "banners");
            if (bannerUrl != null) {
                request.setBannerImageUrl(bannerUrl);
            }
            String logoUrl = fileStorageService.saveImage(logoFile, "logos");
            if (logoUrl != null) {
                request.setEventLogoUrl(logoUrl);
            }

            Event created = eventService.createEvent(request, organizer);
            redirectAttributes.addFlashAttribute(
                    "successMessage",
                    "Event created! Customize your landing page, form, and ticket categories below.");
            return "redirect:/organization/events/" + created.getId() + "/landing-page";

        } catch (IllegalArgumentException ex) {
            model.addAttribute("errorMessage", ex.getMessage());
            return "events/create-event";
        }
    }

    @GetMapping("/organization/manage-events")
    public String manageEvents(Authentication authentication, Model model) {
        User organizer = getCurrentUser(authentication);
        model.addAttribute("events", eventService.getOrganizerEvents(organizer.getId()));
        return "organization/manage-events";
    }

    @GetMapping("/organization/edit-event/{id}")
    public String editEventPage(
            @PathVariable Long id,
            Authentication authentication,
            Model model) {

        User organizer = getCurrentUser(authentication);
        Event event = eventService.getEventById(id);

        if (!event.getOrganizer().getId().equals(organizer.getId())) {
            throw new AccessDeniedException("You cannot edit this event");
        }

        EventRequest request = new EventRequest();
        request.setTitle(event.getTitle());
        request.setDescription(event.getDescription());
        request.setCategory(event.getCategory());
        request.setLocation(event.getLocation());
        request.setEventDate(event.getEventDate().toString());
        request.setCapacity(event.getCapacity());
        request.setStartTime(event.getStartTime());
        request.setEndTime(event.getEndTime());
        request.setEventMode(event.getEventMode());
        request.setOrganizerInformation(event.getOrganizerInformation());
        request.setContactEmail(event.getContactEmail());
        request.setContactPhone(event.getContactPhone());
        request.setRegistrationStartDate(
                event.getRegistrationStartDate() != null
                        ? event.getRegistrationStartDate().toString()
                        : null);
        request.setRegistrationEndDate(
                event.getRegistrationEndDate() != null
                        ? event.getRegistrationEndDate().toString()
                        : null);
        request.setBannerImageUrl(event.getBannerImageUrl());
        request.setEventLogoUrl(event.getEventLogoUrl());

        model.addAttribute("eventRequest", request);
        model.addAttribute("eventId", id);
        return "organization/edit-event";
    }

    @PostMapping("/organization/edit-event/{id}")
    public String updateEvent(
            @PathVariable Long id,
            @Valid @ModelAttribute("eventRequest") EventRequest request,
            BindingResult result,
            @RequestParam(value = "bannerFile", required = false) MultipartFile bannerFile,
            @RequestParam(value = "logoFile", required = false) MultipartFile logoFile,
            Authentication authentication,
            Model model,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentUser(authentication);
        if (result.hasErrors()) {
            model.addAttribute("eventId", id);
            return "organization/edit-event";
        }

        try {
            String bannerUrl = fileStorageService.saveImage(bannerFile, "banners");
            if (bannerUrl != null) {
                request.setBannerImageUrl(bannerUrl);
            }
            String logoUrl = fileStorageService.saveImage(logoFile, "logos");
            if (logoUrl != null) {
                request.setEventLogoUrl(logoUrl);
            }

            eventService.updateEvent(id, request, organizer.getId());
            redirectAttributes.addFlashAttribute("successMessage", "Event updated successfully!");
            return "redirect:/organization/manage-events";

        } catch (IllegalArgumentException | SecurityException ex) {
            model.addAttribute("eventId", id);
            model.addAttribute("errorMessage", ex.getMessage());
            return "organization/edit-event";
        }
    }

    @PostMapping("/organization/events/{id}/toggle-publish")
    public String togglePublish(
            @PathVariable Long id,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentUser(authentication);
        try {
            boolean published = eventService.togglePublish(id, organizer.getId());
            redirectAttributes.addFlashAttribute(
                    "successMessage",
                    published ? "Event landing page published!" : "Event landing page unpublished.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/organization/manage-events";
    }

    @PostMapping("/organization/events/{id}/toggle-registrations")
    public String toggleRegistrations(
            @PathVariable Long id,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentUser(authentication);
        try {
            boolean closed = eventService.toggleRegistrationsClosed(id, organizer.getId());
            redirectAttributes.addFlashAttribute(
                    "successMessage",
                    closed ? "Registrations closed." : "Registrations reopened.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/organization/manage-events";
    }

    @PostMapping("/organization/delete-event/{id}")
    public String deleteEvent(
            @PathVariable Long id,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentUser(authentication);
        eventService.deleteEvent(id, organizer.getId());
        redirectAttributes.addFlashAttribute("successMessage", "Event deleted successfully!");
        return "redirect:/organization/manage-events";
    }

    private User getCurrentUser(Authentication authentication) {
        return userRepository.findByEmail(authentication.getName())
                .orElseThrow(() -> new IllegalArgumentException("User not found"));
    }
}
