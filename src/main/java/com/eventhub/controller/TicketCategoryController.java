package com.eventhub.controller;

import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.eventhub.entity.Event;
import com.eventhub.entity.User;
import com.eventhub.repository.UserRepository;
import com.eventhub.service.EventService;
import com.eventhub.service.TicketCategoryService;

@Controller
@RequestMapping("/organization/events/{eventId}/tickets")
public class TicketCategoryController {

    private final TicketCategoryService ticketCategoryService;
    private final EventService eventService;
    private final UserRepository userRepository;

    public TicketCategoryController(
            TicketCategoryService ticketCategoryService,
            EventService eventService,
            UserRepository userRepository) {
        this.ticketCategoryService = ticketCategoryService;
        this.eventService = eventService;
        this.userRepository = userRepository;
    }

    @GetMapping
    public String showTicketBuilder(
            @PathVariable Long eventId,
            Authentication authentication,
            Model model) {

        User organizer = getCurrentOrganizer(authentication);
        Event event = eventService.getOrganizerLandingPage(eventId, organizer.getId());

        model.addAttribute("event", event);
        model.addAttribute("tickets", ticketCategoryService.getEventTickets(eventId));
        model.addAttribute("usedMap", ticketCategoryService.getUsedSeatsByCategory(eventId));
        model.addAttribute("remainingMap", ticketCategoryService.getRemainingSeatsByCategory(eventId));
        return "builder/ticket-category-builder";
    }

    @PostMapping("/add")
    public String addTicket(
            @PathVariable Long eventId,
            @RequestParam String name,
            @RequestParam(required = false) String description,
            @RequestParam Integer quantity,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentOrganizer(authentication);
        try {
            ticketCategoryService.addTicketCategory(
                    eventId, organizer.getId(), name, description, quantity);
            redirectAttributes.addFlashAttribute(
                    "successMessage", "Ticket category added successfully!");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/organization/events/" + eventId + "/tickets";
    }

    @PostMapping("/{ticketId}/update")
    public String updateTicket(
            @PathVariable Long eventId,
            @PathVariable Long ticketId,
            @RequestParam String name,
            @RequestParam(required = false) String description,
            @RequestParam Integer quantity,
            @RequestParam(defaultValue = "false") boolean active,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentOrganizer(authentication);
        try {
            ticketCategoryService.updateTicketCategory(
                    eventId, ticketId, organizer.getId(), name, description, quantity, active);
            redirectAttributes.addFlashAttribute(
                    "successMessage", "Ticket category updated successfully!");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/organization/events/" + eventId + "/tickets";
    }

    @PostMapping("/{ticketId}/delete")
    public String deleteTicket(
            @PathVariable Long eventId,
            @PathVariable Long ticketId,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentOrganizer(authentication);
        try {
            ticketCategoryService.deleteTicketCategory(eventId, ticketId, organizer.getId());
            redirectAttributes.addFlashAttribute(
                    "successMessage", "Ticket category deleted.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/organization/events/" + eventId + "/tickets";
    }

    @PostMapping("/settings")
    public String updateCapacitySettings(
            @PathVariable Long eventId,
            @RequestParam Integer capacity,
            @RequestParam(required = false) String registrationStartDate,
            @RequestParam(required = false) String registrationEndDate,
            @RequestParam(defaultValue = "false") boolean registrationsClosed,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentOrganizer(authentication);
        try {
            ticketCategoryService.updateCapacityAndWindow(
                    eventId, organizer.getId(), capacity,
                    registrationStartDate, registrationEndDate, registrationsClosed);
            redirectAttributes.addFlashAttribute(
                    "successMessage", "Capacity and registration window updated!");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/organization/events/" + eventId + "/tickets";
    }

    private User getCurrentOrganizer(Authentication authentication) {
        return userRepository.findByEmail(authentication.getName())
                .orElseThrow(() -> new IllegalArgumentException("Organizer not found."));
    }
}
