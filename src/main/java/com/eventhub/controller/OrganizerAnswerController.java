
package com.eventhub.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;

import com.eventhub.entity.EventRegistration;
import com.eventhub.entity.RegistrationAnswer;
import com.eventhub.service.EventRegistrationService;
import com.eventhub.service.RegistrationAnswerService;

import java.util.List;

import org.springframework.security.core.Authentication;

import com.eventhub.repository.UserRepository;
import com.eventhub.entity.User;

@Controller
@RequestMapping("/organization")
public class OrganizerAnswerController {

    private final EventRegistrationService registrationService;
    private final RegistrationAnswerService answerService;
    private final UserRepository userRepository;

    public OrganizerAnswerController(
            EventRegistrationService registrationService,
            RegistrationAnswerService answerService,
            UserRepository userRepository) {

        this.registrationService = registrationService;
        this.answerService = answerService;
        this.userRepository = userRepository;
    }

    @GetMapping("/registration/{registrationId}/answers")
    public String viewAnswers(
            @PathVariable Long registrationId,
            Authentication authentication,
            Model model) {

        User organizer = userRepository
                .findByEmail(authentication.getName())
                .orElseThrow(() ->
                        new IllegalArgumentException("User not found"));

        // Get the registration
        EventRegistration registration =
                registrationService.getRegistrationForOrganizer(
                        registrationId,
                        organizer.getId()
                );

        List<RegistrationAnswer> answers =
                answerService.getRegistrationAnswers(registrationId);

        model.addAttribute("registration", registration);
        model.addAttribute("answers", answers);

        return "organization/registration-answers";
    }
}
