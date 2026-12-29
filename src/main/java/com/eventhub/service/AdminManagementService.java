package com.eventhub.service;

import java.time.LocalDateTime;
import java.util.List;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.eventhub.dto.EventRequest;
import com.eventhub.entity.Event;
import com.eventhub.entity.EventFormField;
import com.eventhub.entity.EventLandingSection;
import com.eventhub.entity.EventRegistration;
import com.eventhub.entity.EventStatus;
import com.eventhub.entity.Organization;
import com.eventhub.entity.RegistrationStatus;
import com.eventhub.entity.Role;
import com.eventhub.entity.TicketCategory;
import com.eventhub.entity.User;
import com.eventhub.repository.EventFormFieldRepository;
import com.eventhub.repository.EventLandingSectionRepository;
import com.eventhub.repository.EventRegistrationRepository;
import com.eventhub.repository.EventRepository;
import com.eventhub.repository.OrganizationRepository;
import com.eventhub.repository.RegistrationAnswerRepository;
import com.eventhub.repository.TicketCategoryRepository;
import com.eventhub.repository.UserRepository;

@Service
public class AdminManagementService {

    private final UserRepository userRepository;
    private final OrganizationRepository organizationRepository;
    private final EventRepository eventRepository;
    private final EventRegistrationRepository registrationRepository;
    private final RegistrationAnswerRepository answerRepository;
    private final EventFormFieldRepository formFieldRepository;
    private final TicketCategoryRepository ticketCategoryRepository;
    private final EventLandingSectionRepository sectionRepository;
    private final AdminActivityLogService activityLogService;
    private final PasswordEncoder passwordEncoder;

    public AdminManagementService(
            UserRepository userRepository,
            OrganizationRepository organizationRepository,
            EventRepository eventRepository,
            EventRegistrationRepository registrationRepository,
            RegistrationAnswerRepository answerRepository,
            EventFormFieldRepository formFieldRepository,
            TicketCategoryRepository ticketCategoryRepository,
            EventLandingSectionRepository sectionRepository,
            AdminActivityLogService activityLogService,
            PasswordEncoder passwordEncoder) {

        this.userRepository = userRepository;
        this.organizationRepository = organizationRepository;
        this.eventRepository = eventRepository;
        this.registrationRepository = registrationRepository;
        this.answerRepository = answerRepository;
        this.formFieldRepository = formFieldRepository;
        this.ticketCategoryRepository = ticketCategoryRepository;
        this.sectionRepository = sectionRepository;
        this.activityLogService = activityLogService;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public User toggleUserEnabled(Long userId, boolean enabled, String adminEmail) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found."));

        if (user.getRole() == Role.ADMIN) {
            throw new IllegalArgumentException("Administrator accounts cannot be deactivated here.");
        }
        if (adminEmail != null && user.getEmail().equalsIgnoreCase(adminEmail)) {
            throw new IllegalArgumentException("You cannot modify your own account status.");
        }

        user.setEnabled(enabled);
        User saved = userRepository.save(user);
        activityLogService.log(
                adminEmail,
                enabled ? "USER_ACTIVATED" : "USER_DEACTIVATED",
                user.getRole().name(),
                user.getId(),
                (enabled ? "Activated " : "Deactivated ") + user.getRole().name().toLowerCase()
                        + " account: " + user.getEmail());
        return saved;
    }

    @Transactional
    public void deleteUserSafely(Long userId, String adminEmail) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found."));

        if (user.getRole() == Role.ADMIN) {
            throw new IllegalArgumentException("Administrator accounts cannot be deleted.");
        }
        if (adminEmail != null && user.getEmail().equalsIgnoreCase(adminEmail)) {
            throw new IllegalArgumentException("You cannot delete your own account.");
        }

        // Delete registrations owned by this attendee (if any)
        List<EventRegistration> userRegistrations =
                registrationRepository.findByAttendee_IdOrderByRegisteredAtDesc(userId);
        for (EventRegistration reg : userRegistrations) {
            answerRepository.deleteByRegistration_Id(reg.getId());
            registrationRepository.delete(reg);
        }

        // Delete events owned by this organizer (if any)
        List<Event> orgEvents = eventRepository.findByOrganizer_IdOrderByEventDateAsc(userId);
        for (Event evt : orgEvents) {
            deleteEventCascade(evt);
        }

        // Delete organization profile if present
        organizationRepository.findByUser_Id(userId).ifPresent(org -> {
            org.setUser(null);
            organizationRepository.delete(org);
        });

        String deletedEmail = user.getEmail();
        String deletedRole = user.getRole().name();
        userRepository.delete(user);

        activityLogService.log(
                adminEmail,
                "USER_DELETED",
                deletedRole,
                userId,
                "Deleted " + deletedRole.toLowerCase() + " account: " + deletedEmail);
    }

    @Transactional
    public void approveEvent(Long eventId, String adminEmail) {
        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new IllegalArgumentException("Event not found."));
        event.setStatus(EventStatus.APPROVED);
        event.setRejectionReason(null);
        eventRepository.save(event);

        activityLogService.log(
                adminEmail,
                "EVENT_APPROVED",
                "EVENT",
                eventId,
                "Approved event: " + event.getTitle());
    }

    @Transactional
    public void rejectEvent(Long eventId, String reason, String adminEmail) {
        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new IllegalArgumentException("Event not found."));
        String cleanReason = (reason != null && !reason.isBlank())
                ? reason.trim()
                : "Rejected by platform administrator.";
        event.setStatus(EventStatus.REJECTED);
        event.setLandingPagePublished(false);
        event.setRejectionReason(cleanReason);
        eventRepository.save(event);

        activityLogService.log(
                adminEmail,
                "EVENT_REJECTED",
                "EVENT",
                eventId,
                "Rejected event '" + event.getTitle() + "' — Reason: " + cleanReason);
    }

    @Transactional
    public void updateEventAsAdmin(Long eventId, EventRequest request, String adminEmail) {
        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new IllegalArgumentException("Event not found."));
        event.setTitle(request.getTitle().trim());
        event.setDescription(request.getDescription().trim());
        event.setCategory(request.getCategory().trim());
        event.setLocation(request.getLocation().trim());
        event.setEventDate(LocalDateTime.parse(request.getEventDate().trim()));
        event.setCapacity(request.getCapacity());
        if (request.getEventMode() != null && !request.getEventMode().isBlank()) {
            event.setEventMode(request.getEventMode().trim().toUpperCase());
        }
        eventRepository.save(event);

        activityLogService.log(
                adminEmail,
                "EVENT_EDITED",
                "EVENT",
                eventId,
                "Edited event details for: " + event.getTitle());
    }

    @Transactional
    public void deleteEventAsAdmin(Long eventId, String adminEmail) {
        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new IllegalArgumentException("Event not found."));
        String title = event.getTitle();
        deleteEventCascade(event);

        activityLogService.log(
                adminEmail,
                "EVENT_DELETED",
                "EVENT",
                eventId,
                "Deleted event: " + title);
    }

    private void deleteEventCascade(Event event) {
        Long eventId = event.getId();
        List<EventRegistration> regs = registrationRepository.findByEvent_IdOrderByRegisteredAtDesc(eventId);
        for (EventRegistration reg : regs) {
            answerRepository.deleteByRegistration_Id(reg.getId());
        }
        registrationRepository.deleteAll(regs);

        List<EventFormField> fields = formFieldRepository.findByEvent_IdOrderByDisplayOrderAsc(eventId);
        formFieldRepository.deleteAll(fields);

        List<TicketCategory> tickets = ticketCategoryRepository.findByEvent_IdOrderByIdAsc(eventId);
        ticketCategoryRepository.deleteAll(tickets);

        List<EventLandingSection> sections = sectionRepository.findByEvent_IdOrderByDisplayOrderAscIdAsc(eventId);
        sectionRepository.deleteAll(sections);

        eventRepository.delete(event);
    }

    @Transactional
    public void cancelRegistrationAsAdmin(Long registrationId, String adminEmail) {
        EventRegistration registration = registrationRepository.findById(registrationId)
                .orElseThrow(() -> new IllegalArgumentException("Registration not found."));
        if (registration.getStatus() == RegistrationStatus.CANCELLED) {
            throw new IllegalArgumentException("Registration is already cancelled.");
        }
        registration.setStatus(RegistrationStatus.CANCELLED);
        registrationRepository.save(registration);

        activityLogService.log(
                adminEmail,
                "REGISTRATION_CANCELLED",
                "REGISTRATION",
                registrationId,
                "Cancelled registration " + registration.getRegistrationCode()
                        + " for event: " + registration.getEvent().getTitle());
    }

    @Transactional
    public User updateAdminProfile(String currentEmail, String fullName, String newEmail) {
        User admin = userRepository.findByEmail(currentEmail)
                .orElseThrow(() -> new IllegalArgumentException("Admin account not found."));

        if (fullName == null || fullName.isBlank()) {
            throw new IllegalArgumentException("Full name is required.");
        }
        if (newEmail == null || newEmail.isBlank()) {
            throw new IllegalArgumentException("Email address is required.");
        }
        String normalizedEmail = newEmail.trim().toLowerCase();
        if (userRepository.existsByEmailAndIdNot(normalizedEmail, admin.getId())) {
            throw new IllegalArgumentException("Another account already uses that email.");
        }

        admin.setFullName(fullName.trim());
        admin.setEmail(normalizedEmail);
        User saved = userRepository.save(admin);

        activityLogService.log(
                normalizedEmail,
                "PROFILE_UPDATED",
                "ADMIN",
                admin.getId(),
                "Updated admin profile (name/email).");
        return saved;
    }

    @Transactional
    public void changeAdminPassword(
            String adminEmail,
            String currentPassword,
            String newPassword,
            String confirmPassword) {

        User admin = userRepository.findByEmail(adminEmail)
                .orElseThrow(() -> new IllegalArgumentException("Admin account not found."));

        if (currentPassword == null || !passwordEncoder.matches(currentPassword, admin.getPassword())) {
            throw new IllegalArgumentException("Current password is incorrect.");
        }
        if (newPassword == null || newPassword.length() < 8) {
            throw new IllegalArgumentException("New password must be at least 8 characters.");
        }
        if (!newPassword.equals(confirmPassword)) {
            throw new IllegalArgumentException("New password and confirmation do not match.");
        }

        admin.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(admin);

        activityLogService.log(
                adminEmail,
                "PASSWORD_CHANGED",
                "ADMIN",
                admin.getId(),
                "Changed administrator account password.");
    }
}
