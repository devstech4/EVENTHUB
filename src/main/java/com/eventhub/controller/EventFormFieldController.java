
package com.eventhub.controller;

import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.eventhub.dto.EventFormFieldRequest;
import com.eventhub.entity.Event;
import com.eventhub.entity.EventFormField;
import com.eventhub.entity.FormFieldType;
import com.eventhub.entity.User;
import com.eventhub.repository.UserRepository;
import com.eventhub.service.EventFormFieldService;
import com.eventhub.service.EventService;

import jakarta.validation.Valid;

@Controller
@RequestMapping("/organization/events/{eventId}/form-builder")
public class EventFormFieldController {

    private final EventFormFieldService fieldService;
    private final EventService eventService;
    private final UserRepository userRepository;

    public EventFormFieldController(
            EventFormFieldService fieldService,
            EventService eventService,
            UserRepository userRepository) {

        this.fieldService = fieldService;
        this.eventService = eventService;
        this.userRepository = userRepository;
    }

    // Open form builder
    @GetMapping
    public String showFormBuilder(
            @PathVariable Long eventId,
            Authentication authentication,
            Model model) {

        User organizer = getCurrentOrganizer(authentication);

        Event event = eventService.getOrganizerLandingPage(
                eventId, organizer.getId());

        model.addAttribute("event", event);

        model.addAttribute(
                "fields",
                fieldService.getEventFields(eventId));

        model.addAttribute(
                "fieldRequest",
                new EventFormFieldRequest());

        model.addAttribute(
                "fieldTypes",
                FormFieldType.values());

        return "organization/form-builder";
    }

    // Add a field
    @PostMapping("/add")
    public String addField(
            @PathVariable Long eventId,
            @Valid @ModelAttribute("fieldRequest")
            EventFormFieldRequest request,
            BindingResult result,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentOrganizer(authentication);

        if (result.hasErrors()) {
            redirectAttributes.addFlashAttribute(
                    "errorMessage",
                    "Please enter a valid field label and type.");

            return "redirect:/organization/events/"
                    + eventId + "/form-builder";
        }

        try {
            fieldService.addField(
                    eventId, request, organizer.getId());

            redirectAttributes.addFlashAttribute(
                    "successMessage",
                    "Registration field added successfully!");

        } catch (IllegalArgumentException e) {

            redirectAttributes.addFlashAttribute(
                    "errorMessage", e.getMessage());
        }

        return "redirect:/organization/events/"
                + eventId + "/form-builder";
    }

    // Update a field
    @PostMapping("/update/{fieldId}")
    public String updateField(
            @PathVariable Long eventId,
            @PathVariable Long fieldId,
            @Valid @ModelAttribute("fieldRequest")
            EventFormFieldRequest request,
            BindingResult result,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentOrganizer(authentication);

        if (result.hasErrors()) {
            redirectAttributes.addFlashAttribute(
                    "errorMessage",
                    "Please enter valid field information.");

            return "redirect:/organization/events/"
                    + eventId + "/form-builder";
        }

        try {
            fieldService.updateField(
                    eventId,
                    fieldId,
                    request,
                    organizer.getId());

            redirectAttributes.addFlashAttribute(
                    "successMessage",
                    "Registration field updated successfully!");

        } catch (IllegalArgumentException e) {

            redirectAttributes.addFlashAttribute(
                    "errorMessage", e.getMessage());
        }

        return "redirect:/organization/events/"
                + eventId + "/form-builder";
    }

    // Delete a field
    @PostMapping("/delete/{fieldId}")
    public String deleteField(
            @PathVariable Long eventId,
            @PathVariable Long fieldId,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentOrganizer(authentication);

        try {
            fieldService.deleteField(
                    eventId, fieldId, organizer.getId());

            redirectAttributes.addFlashAttribute(
                    "successMessage",
                    "Registration field deleted successfully!");

        } catch (IllegalArgumentException e) {

            redirectAttributes.addFlashAttribute(
                    "errorMessage", e.getMessage());
        }

        return "redirect:/organization/events/"
                + eventId + "/form-builder";
    }

    // Find logged-in organizer
    private User getCurrentOrganizer(Authentication authentication) {

        if (authentication == null) {
            throw new IllegalArgumentException(
                    "Please log in first");
        }

        return userRepository.findByEmail(authentication.getName())
                .orElseThrow(() ->
                    new IllegalArgumentException("Organizer not found"));
    }
}
