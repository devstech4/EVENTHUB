package com.eventhub.controller;

import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.eventhub.entity.Event;
import com.eventhub.entity.EventRegistration;
import com.eventhub.entity.RegistrationStatus;
import com.eventhub.entity.User;
import com.eventhub.repository.EventRegistrationRepository;
import com.eventhub.repository.EventRepository;
import com.eventhub.repository.UserRepository;
import com.eventhub.service.EventRegistrationService;
import com.eventhub.service.TicketCategoryService;

@Controller
public class EventRegistrationController {

    private final EventRegistrationService registrationService;
    private final UserRepository userRepository;
    private final EventRepository eventRepository;
    private final EventRegistrationRepository registrationRepository;
    private final TicketCategoryService ticketCategoryService;

    public EventRegistrationController(
            EventRegistrationService registrationService,
            UserRepository userRepository,
            EventRepository eventRepository,
            EventRegistrationRepository registrationRepository,
            TicketCategoryService ticketCategoryService) {

        this.registrationService = registrationService;
        this.userRepository = userRepository;
        this.eventRepository = eventRepository;
        this.registrationRepository = registrationRepository;
        this.ticketCategoryService = ticketCategoryService;
    }

    @PostMapping("/events/{eventId}/register")
    public String registerForEvent(
            @PathVariable Long eventId,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        try {
            User attendee = getCurrentUser(authentication);
            Long regId = registrationService.registerForEvent(eventId, attendee);
            redirectAttributes.addFlashAttribute("authorizedRegistrationId", regId);
            redirectAttributes.addFlashAttribute(
                    "successMessage", "Successfully registered for the event!");
            return "redirect:/registration-success/" + regId;

        } catch (IllegalArgumentException e) {
            redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
            return "redirect:/events/" + eventId;
        }
    }

    @GetMapping("/attendee/my-registrations")
    public String myRegistrations(Authentication authentication, Model model) {
        User attendee = getCurrentUser(authentication);
        model.addAttribute(
                "registrations",
                registrationService.getMyRegistrations(attendee.getId()));
        return "attendee/my-registrations";
    }

    @PostMapping("/attendee/cancel-registration/{registrationId}")
    public String cancelRegistration(
            @PathVariable Long registrationId,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        try {
            User attendee = getCurrentUser(authentication);
            registrationService.cancelRegistration(registrationId, attendee.getId());
            redirectAttributes.addFlashAttribute(
                    "successMessage", "Registration cancelled successfully.");
        } catch (IllegalArgumentException | SecurityException e) {
            redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
        }
        return "redirect:/attendee/my-registrations";
    }

    @GetMapping("/organization/event-registrations/{eventId}")
    public String eventRegistrations(
            @PathVariable Long eventId,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) Long ticketCategoryId,
            @RequestParam(required = false) String regDate,
            Authentication authentication,
            Model model) {

        User organizer = getCurrentUser(authentication);

        try {
            List<EventRegistration> filtered = registrationService.searchEventRegistrations(
                    eventId, organizer.getId(), keyword, ticketCategoryId, regDate);
            Event event = eventRepository.findById(eventId).orElse(null);

            long totalActive = registrationRepository.countByEvent_IdAndStatus(
                    eventId, RegistrationStatus.REGISTERED);
            long seatsRemaining = event != null
                    ? Math.max(0L, event.getCapacity() - totalActive)
                    : 0L;

            List<EventRegistration> allForChart =
                    registrationService.getEventRegistrations(eventId, organizer.getId());
            Map<String, Long> dailyCounts = new LinkedHashMap<>();
            DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy-MM-dd");
            for (int i = allForChart.size() - 1; i >= 0; i--) {
                EventRegistration r = allForChart.get(i);
                if (r.getRegisteredAt() != null) {
                    String day = r.getRegisteredAt().format(fmt);
                    dailyCounts.merge(day, 1L, Long::sum);
                }
            }

            model.addAttribute("registrations", filtered);
            model.addAttribute("event", event);
            model.addAttribute("eventId", eventId);
            model.addAttribute("tickets", ticketCategoryService.getEventTickets(eventId));
            model.addAttribute("usedMap", ticketCategoryService.getUsedSeatsByCategory(eventId));
            model.addAttribute("remainingMap",
                    ticketCategoryService.getRemainingSeatsByCategory(eventId));
            model.addAttribute("totalActive", totalActive);
            model.addAttribute("seatsRemaining", seatsRemaining);
            model.addAttribute("chartLabels", new ArrayList<>(dailyCounts.keySet()));
            model.addAttribute("chartValues", new ArrayList<>(dailyCounts.values()));
            model.addAttribute("keyword", keyword);
            model.addAttribute("selectedTicketCategoryId", ticketCategoryId);
            model.addAttribute("regDate", regDate);

            return "organization/event-registrations";

        } catch (SecurityException e) {
            throw new AccessDeniedException(e.getMessage());
        }
    }

    private User getCurrentUser(Authentication authentication) {
        if (authentication == null || !authentication.isAuthenticated()) {
            throw new AccessDeniedException("Please login first.");
        }
        return userRepository.findByEmail(authentication.getName())
                .orElseThrow(() -> new IllegalArgumentException("User not found"));
    }
}
