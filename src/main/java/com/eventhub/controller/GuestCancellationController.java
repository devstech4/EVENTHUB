
package com.eventhub.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.eventhub.entity.EventRegistration;
import com.eventhub.service.EventRegistrationService;

@Controller
public class GuestCancellationController {

    private final EventRegistrationService registrationService;

    public GuestCancellationController(
            EventRegistrationService registrationService) {
        this.registrationService = registrationService;
    }

    // Display cancellation confirmation page
    @GetMapping("/guest/cancel-registration/{registrationId}")
    public String showCancellationPage(
            @PathVariable Long registrationId,
            @RequestParam String token,
            Model model) {

        try {
            EventRegistration registration =
                    registrationService.validateGuestCancellationToken(
                            registrationId, token);

            model.addAttribute("registration", registration);
            model.addAttribute("token", token);

            return "guest/cancel-registration";

        } catch (Exception exception) {

            model.addAttribute("errorMessage",
                    exception.getMessage());

            return "guest/cancellation-result";
        }
    }

    // Actually cancel registration
    @PostMapping("/guest/cancel-registration/{registrationId}")
    public String cancelGuestRegistration(
            @PathVariable Long registrationId,
            @RequestParam String token,
            RedirectAttributes redirectAttributes) {

        try {
            registrationService.cancelGuestRegistration(
                    registrationId, token);

            redirectAttributes.addFlashAttribute(
                    "successMessage",
                    "Your event registration has been cancelled successfully.");

            return "redirect:/guest/cancellation-success";

        } catch (Exception exception) {

            redirectAttributes.addFlashAttribute(
                    "errorMessage",
                    exception.getMessage());

            return "redirect:/guest/cancellation-failed";
        }
    }

    @GetMapping("/guest/cancellation-success")
    public String cancellationSuccess() {
        return "guest/cancellation-result";
    }

    @GetMapping("/guest/cancellation-failed")
    public String cancellationFailed() {
        return "guest/cancellation-result";
    }
}
