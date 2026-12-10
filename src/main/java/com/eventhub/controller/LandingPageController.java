package com.eventhub.controller;

import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.eventhub.dto.EventLandingPageRequest;
import com.eventhub.entity.Event;
import com.eventhub.entity.User;
import com.eventhub.repository.UserRepository;
import com.eventhub.service.EventFormFieldService;
import com.eventhub.service.EventService;
import com.eventhub.service.FileStorageService;
import com.eventhub.service.LandingPageService;
import com.eventhub.service.TicketCategoryService;

import jakarta.validation.Valid;

@Controller
@RequestMapping("/organization/events/{eventId}/landing-page")
public class LandingPageController {

    private final EventService eventService;
    private final LandingPageService landingPageService;
    private final TicketCategoryService ticketCategoryService;
    private final EventFormFieldService formFieldService;
    private final FileStorageService fileStorageService;
    private final UserRepository userRepository;

    public LandingPageController(
            EventService eventService,
            LandingPageService landingPageService,
            TicketCategoryService ticketCategoryService,
            EventFormFieldService formFieldService,
            FileStorageService fileStorageService,
            UserRepository userRepository) {
        this.eventService = eventService;
        this.landingPageService = landingPageService;
        this.ticketCategoryService = ticketCategoryService;
        this.formFieldService = formFieldService;
        this.fileStorageService = fileStorageService;
        this.userRepository = userRepository;
    }

    @GetMapping
    public String showBuilder(
            @PathVariable Long eventId,
            Authentication authentication,
            Model model) {

        User organizer = getCurrentOrganizer(authentication);
        Event event = eventService.getOrganizerLandingPage(eventId, organizer.getId());

        EventLandingPageRequest request = new EventLandingPageRequest();
        request.setBannerImageUrl(event.getBannerImageUrl());
        request.setEventLogoUrl(event.getEventLogoUrl());
        request.setShortDescription(event.getShortDescription());
        request.setOrganizerInformation(event.getOrganizerInformation());
        request.setLandingTemplate(
                event.getLandingTemplate() != null ? event.getLandingTemplate() : "CLASSIC");
        request.setPrimaryColor(
                event.getPrimaryColor() != null ? event.getPrimaryColor() : "#2563eb");
        request.setAccentColor(
                event.getAccentColor() != null ? event.getAccentColor() : "#0f172a");
        request.setFontFamily(
                event.getFontFamily() != null ? event.getFontFamily() : "Inter, Arial, sans-serif");
        request.setHeroHeading(
                event.getHeroHeading() != null ? event.getHeroHeading() : event.getTitle());
        request.setHighlights(event.getHighlights());
        request.setLandingPagePublished(event.isLandingPagePublished());

        model.addAttribute("event", event);
        model.addAttribute("landingPage", request);
        model.addAttribute("sections", landingPageService.getSections(eventId));
        return "builder/landing-page-builder";
    }

    @PostMapping
    public String updateAppearance(
            @PathVariable Long eventId,
            @Valid @ModelAttribute("landingPage") EventLandingPageRequest request,
            BindingResult result,
            @RequestParam(value = "bannerFile", required = false) MultipartFile bannerFile,
            @RequestParam(value = "logoFile", required = false) MultipartFile logoFile,
            Authentication authentication,
            Model model,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentOrganizer(authentication);
        if (result.hasErrors()) {
            Event event = eventService.getOrganizerLandingPage(eventId, organizer.getId());
            model.addAttribute("event", event);
            model.addAttribute("sections", landingPageService.getSections(eventId));
            return "builder/landing-page-builder";
        }

        try {
            String uploadedBanner = fileStorageService.saveImage(bannerFile, "banners");
            if (uploadedBanner != null) {
                request.setBannerImageUrl(uploadedBanner);
            }
            String uploadedLogo = fileStorageService.saveImage(logoFile, "logos");
            if (uploadedLogo != null) {
                request.setEventLogoUrl(uploadedLogo);
            }

            eventService.updateLandingPage(eventId, request, organizer.getId());
            redirectAttributes.addFlashAttribute(
                    "successMessage", "Landing page appearance & settings updated!");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/organization/events/" + eventId + "/landing-page";
    }

    @PostMapping("/sections/add")
    public String addSection(
            @PathVariable Long eventId,
            @RequestParam String sectionType,
            @RequestParam String title,
            @RequestParam String content,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentOrganizer(authentication);
        try {
            landingPageService.addSection(eventId, organizer.getId(), sectionType, title, content);
            redirectAttributes.addFlashAttribute("successMessage", "Section added to landing page!");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/organization/events/" + eventId + "/landing-page";
    }

    @PostMapping("/sections/{sectionId}/update")
    public String updateSection(
            @PathVariable Long eventId,
            @PathVariable Long sectionId,
            @RequestParam String sectionType,
            @RequestParam String title,
            @RequestParam String content,
            @RequestParam(defaultValue = "false") boolean visible,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentOrganizer(authentication);
        try {
            landingPageService.updateSection(
                    eventId, sectionId, organizer.getId(), sectionType, title, content, visible);
            redirectAttributes.addFlashAttribute("successMessage", "Section updated!");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/organization/events/" + eventId + "/landing-page";
    }

    @PostMapping("/sections/{sectionId}/delete")
    public String deleteSection(
            @PathVariable Long eventId,
            @PathVariable Long sectionId,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentOrganizer(authentication);
        try {
            landingPageService.deleteSection(eventId, sectionId, organizer.getId());
            redirectAttributes.addFlashAttribute("successMessage", "Section removed.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/organization/events/" + eventId + "/landing-page";
    }

    @PostMapping("/sections/{sectionId}/move")
    public String moveSection(
            @PathVariable Long eventId,
            @PathVariable Long sectionId,
            @RequestParam String direction,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentOrganizer(authentication);
        try {
            landingPageService.moveSection(eventId, sectionId, organizer.getId(), direction);
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("errorMessage", ex.getMessage());
        }
        return "redirect:/organization/events/" + eventId + "/landing-page";
    }

    @PostMapping("/sections/reorder")
    public String reorderSections(
            @PathVariable Long eventId,
            @RequestParam String sectionOrder,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        User organizer = getCurrentOrganizer(authentication);
        try {
            List<Long> ids = Arrays.stream(sectionOrder.split(","))
                    .map(String::trim)
                    .filter(s -> !s.isEmpty())
                    .map(Long::valueOf)
                    .collect(Collectors.toList());
            landingPageService.reorderSections(eventId, organizer.getId(), ids);
            redirectAttributes.addFlashAttribute("successMessage", "Section order saved!");
        } catch (Exception ex) {
            redirectAttributes.addFlashAttribute("errorMessage", "Could not reorder sections.");
        }
        return "redirect:/organization/events/" + eventId + "/landing-page";
    }

    @GetMapping("/preview")
    public String previewLandingPage(
            @PathVariable Long eventId,
            Authentication authentication,
            Model model) {

        User organizer = getCurrentOrganizer(authentication);
        Event event = eventService.getOrganizerLandingPage(eventId, organizer.getId());

        model.addAttribute("event", event);
        model.addAttribute("sections", landingPageService.getVisibleSections(eventId));
        model.addAttribute("tickets", ticketCategoryService.getActiveEventTickets(eventId));
        model.addAttribute("remainingMap", ticketCategoryService.getRemainingSeatsByCategory(eventId));
        model.addAttribute("fields", formFieldService.getEventFields(eventId));
        model.addAttribute("totalRemainingSeats", event.getCapacity());
        model.addAttribute("registrationOpen", !event.isRegistrationsClosed());
        model.addAttribute("closedReason", event.isRegistrationsClosed() ? "Registrations are currently closed." : null);
        model.addAttribute("previewMode", true);
        return "builder/landing-page-preview";
    }

    private User getCurrentOrganizer(Authentication authentication) {
        return userRepository.findByEmail(authentication.getName())
                .orElseThrow(() -> new IllegalArgumentException("Organizer not found."));
    }
}
