package com.eventhub.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;

import com.eventhub.entity.Event;
import com.eventhub.service.EventFormFieldService;
import com.eventhub.service.EventService;
import com.eventhub.service.TicketCategoryService;

@Controller
@RequestMapping("/events")
public class RegistrationFormController {

    private final EventService eventService;
    private final EventFormFieldService eventFormFieldService;
    private final TicketCategoryService ticketCategoryService;

    public RegistrationFormController(
            EventService eventService,
            EventFormFieldService eventFormFieldService,
            TicketCategoryService ticketCategoryService) {

        this.eventService = eventService;
        this.eventFormFieldService = eventFormFieldService;
        this.ticketCategoryService = ticketCategoryService;
    }

    @GetMapping("/{eventId}/registration-form")
    public String showRegistrationForm(
            @PathVariable Long eventId,
            Model model) {

        try {
            Event event = eventService.getPublishedLandingPage(eventId);
            model.addAttribute("event", event);
            model.addAttribute("fields", eventFormFieldService.getEventFields(eventId));
            model.addAttribute("tickets", ticketCategoryService.getActiveEventTickets(eventId));
            model.addAttribute("remainingMap",
                    ticketCategoryService.getRemainingSeatsByCategory(eventId));
            return "events/registration-form";

        } catch (IllegalArgumentException exception) {
            model.addAttribute("errorMessage", exception.getMessage());
            return "error/404";
        }
    }
}
