package com.eventhub.controller;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.util.MultiValueMap;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.eventhub.dto.GuestRegistrationRequest;
import com.eventhub.dto.GuestRegistrationResult;
import com.eventhub.entity.Event;
import com.eventhub.entity.EventRegistration;
import com.eventhub.entity.User;
import com.eventhub.repository.EventRegistrationRepository;
import com.eventhub.repository.EventRepository;
import com.eventhub.repository.UserRepository;
import com.eventhub.service.RegistrationAnswerService;
import com.eventhub.service.RegistrationWorkflowService;

import jakarta.validation.Valid;

@Controller
public class RegistrationAnswerController {

    private final RegistrationWorkflowService workflowService;
    private final UserRepository userRepository;
    private final EventRegistrationRepository registrationRepository;
    private final EventRepository eventRepository;
    private final RegistrationAnswerService answerService;

    public RegistrationAnswerController(
            RegistrationWorkflowService workflowService,
            UserRepository userRepository,
            EventRegistrationRepository registrationRepository,
            EventRepository eventRepository,
            RegistrationAnswerService answerService) {

        this.workflowService = workflowService;
        this.userRepository = userRepository;
        this.registrationRepository = registrationRepository;
        this.eventRepository = eventRepository;
        this.answerService = answerService;
    }

    @PostMapping("/events/{eventId}/register-custom")
    public String registerWithCustomAnswers(
            @PathVariable Long eventId,
            @Valid @ModelAttribute GuestRegistrationRequest guestRequest,
            BindingResult bindingResult,
            @RequestParam(required = false) Long ticketCategoryId,
            @RequestParam(required = false) String source,
            @RequestParam MultiValueMap<String, String> formData,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        try {
            Map<Long, String> customAnswers = new HashMap<>();
            for (Map.Entry<String, List<String>> entry : formData.entrySet()) {
                String key = entry.getKey();
                if (key.startsWith("answers[") && key.endsWith("]")) {
                    String fieldIdText = key.substring(8, key.length() - 1);
                    Long fieldId = Long.valueOf(fieldIdText);
                    String answer = String.join(",", entry.getValue());
                    customAnswers.put(fieldId, answer);
                }
            }

            boolean loggedIn = authentication != null
                    && authentication.isAuthenticated()
                    && !"anonymousUser".equals(authentication.getPrincipal());

            Long registrationId;
            if (loggedIn) {
                User attendee = userRepository.findByEmail(authentication.getName())
                        .orElseThrow(() -> new IllegalArgumentException("User account not found."));

                registrationId = workflowService.registerWithAnswers(
                        eventId,
                        attendee,
                        ticketCategoryId,
                        guestRequest.getAttendeePhone(),
                        customAnswers);
            } else {
                if (bindingResult.hasErrors()) {
                    redirectAttributes.addFlashAttribute(
                            "errorMessage",
                            bindingResult.getFieldError().getDefaultMessage());
                    return buildErrorRedirect(eventId, source);
                }

                GuestRegistrationResult result = workflowService.registerGuestWithAnswers(
                        eventId,
                        guestRequest.getAttendeeName(),
                        guestRequest.getAttendeeEmail(),
                        guestRequest.getAttendeePhone(),
                        ticketCategoryId,
                        customAnswers);

                registrationId = result.getRegistrationId();
                redirectAttributes.addFlashAttribute(
                        "guestCancellationToken", result.getCancellationToken());
            }

            redirectAttributes.addFlashAttribute("authorizedRegistrationId", registrationId);
            redirectAttributes.addFlashAttribute(
                    "successMessage", "Registration confirmed!");
            return "redirect:/registration-success/" + registrationId;

        } catch (Exception exception) {
            redirectAttributes.addFlashAttribute(
                    "errorMessage",
                    exception.getMessage() != null
                            ? exception.getMessage()
                            : "Registration failed. Please try again.");
            return buildErrorRedirect(eventId, source);
        }
    }

    @GetMapping("/registration-success/{registrationId}")
    public String showRegistrationSuccess(
            @PathVariable Long registrationId,
            Authentication authentication,
            Model model) {

        EventRegistration registration = registrationRepository.findById(registrationId)
                .orElseThrow(() -> new IllegalArgumentException("Registration not found."));

        Object authorizedId = model.asMap().get("authorizedRegistrationId");
        boolean hasFlashAccess = authorizedId != null
                && registrationId.equals(Long.valueOf(authorizedId.toString()));

        boolean isOwner = false;
        if (authentication != null && authentication.isAuthenticated()
                && !"anonymousUser".equals(authentication.getPrincipal())
                && registration.getAttendee() != null) {
            isOwner = registration.getAttendee().getEmail().equalsIgnoreCase(authentication.getName());
        }

        if (!hasFlashAccess && !isOwner) {
            throw new AccessDeniedException("You cannot view this registration confirmation.");
        }

        model.addAttribute("registration", registration);
        model.addAttribute("event", registration.getEvent());
        model.addAttribute("answers", answerService.getRegistrationAnswers(registrationId));
        return "public/registration-success";
    }

    private String buildErrorRedirect(Long eventId, String source) {
        if ("public".equalsIgnoreCase(source)) {
            Event event = eventRepository.findById(eventId).orElse(null);
            if (event != null && event.getSlug() != null && !event.getSlug().isBlank()) {
                return "redirect:/event/" + event.getSlug() + "#register-section";
            }
        }
        return "redirect:/events/" + eventId + "/registration-form";
    }
}
