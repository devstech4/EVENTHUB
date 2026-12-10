
package com.eventhub.service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.HexFormat;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.eventhub.dto.GuestRegistrationResult;
import com.eventhub.entity.Event;
import com.eventhub.entity.EventRegistration;
import com.eventhub.entity.EventStatus;
import com.eventhub.entity.RegistrationStatus;
import com.eventhub.entity.TicketCategory;
import com.eventhub.entity.User;
import com.eventhub.repository.EventRegistrationRepository;
import com.eventhub.repository.EventRepository;
import com.eventhub.repository.TicketCategoryRepository;

@Service
public class EventRegistrationService {

    private final EventRegistrationRepository registrationRepository;
    private final EventRepository eventRepository;
    private final TicketCategoryRepository ticketCategoryRepository;

    public EventRegistrationService(
            EventRegistrationRepository registrationRepository,
            EventRepository eventRepository,
            TicketCategoryRepository ticketCategoryRepository) {

        this.registrationRepository = registrationRepository;
        this.eventRepository = eventRepository;
        this.ticketCategoryRepository = ticketCategoryRepository;
    }

    // =====================================================
    // 1. LOGGED-IN ATTENDEE REGISTRATION
    // =====================================================

    @Transactional
    public Long registerForEvent(Long eventId, User attendee) {
        return registerForEvent(eventId, attendee, null, null);
    }

    @Transactional
    public Long registerForEvent(
            Long eventId,
            User attendee,
            Long ticketCategoryId,
            String attendeePhone) {

        if (attendee == null || attendee.getId() == null) {
            throw new IllegalArgumentException(
                    "Valid attendee account is required.");
        }

        validateOptionalPhone(attendeePhone);

        // Lock event row to prevent overbooking
        Event event = eventRepository.findByIdForUpdate(eventId)
                .orElseThrow(() ->
                        new IllegalArgumentException("Event not found."));

        validateEventForRegistration(event);

        // Check existing registration
        EventRegistration registration = registrationRepository
                .findByEvent_IdAndAttendee_Id(
                        eventId, attendee.getId())
                .orElse(null);

        if (registration != null
                && registration.getStatus()
                        == RegistrationStatus.REGISTERED) {

            throw new IllegalArgumentException(
                    "You have already registered for this event.");
        }

        // Check available capacity & resolve ticket category
        checkEventCapacity(eventId, event);
        TicketCategory category = resolveAndCheckTicketCategory(eventId, ticketCategoryId);

        // Reactivate cancelled registration
        if (registration != null) {

            registration.setStatus(RegistrationStatus.REGISTERED);
            registration.setTicketCategory(category);
            if (attendeePhone != null && !attendeePhone.isBlank()) {
                registration.setAttendeePhone(attendeePhone.trim());
            }

            EventRegistration savedRegistration =
                    registrationRepository.save(registration);

            return savedRegistration.getId();
        }

        // Create new registration
        EventRegistration newRegistration = new EventRegistration();

        newRegistration.setEvent(event);
        newRegistration.setAttendee(attendee);
        newRegistration.setTicketCategory(category);
        newRegistration.setAttendeePhone(
                attendeePhone != null && !attendeePhone.isBlank()
                        ? attendeePhone.trim()
                        : null);
        newRegistration.setStatus(RegistrationStatus.REGISTERED);

        EventRegistration savedRegistration =
                registrationRepository.save(newRegistration);

        return savedRegistration.getId();
    }


    // =====================================================
    // 2. GUEST REGISTRATION
    // =====================================================

    @Transactional
    public GuestRegistrationResult registerGuestForEvent(
            Long eventId,
            String attendeeName,
            String attendeeEmail) {
        return registerGuestForEvent(eventId, attendeeName, attendeeEmail, null, null);
    }

    @Transactional
    public GuestRegistrationResult registerGuestForEvent(
            Long eventId,
            String attendeeName,
            String attendeeEmail,
            String attendeePhone,
            Long ticketCategoryId) {

        // Validate guest name
        if (attendeeName == null || attendeeName.trim().isEmpty()) {
            throw new IllegalArgumentException(
                    "Name is required.");
        }

        // Validate guest email
        if (attendeeEmail == null || attendeeEmail.trim().isEmpty()) {
            throw new IllegalArgumentException(
                    "Email is required.");
        }

        attendeeName = attendeeName.trim();
        attendeeEmail = attendeeEmail.trim().toLowerCase();

        if (attendeeName.length() > 150
                || attendeeEmail.length() > 150) {

            throw new IllegalArgumentException(
                    "Name or email exceeds the allowed length.");
        }

        if (!attendeeEmail.matches(
                "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$")) {

            throw new IllegalArgumentException(
                    "Please enter a valid email address.");
        }

        validateOptionalPhone(attendeePhone);

        // Lock event row
        Event event = eventRepository.findByIdForUpdate(eventId)
                .orElseThrow(() ->
                        new IllegalArgumentException("Event not found."));

        validateEventForRegistration(event);

        // Check duplicate guest registration
        boolean alreadyRegistered =
                registrationRepository
                        .existsByEvent_IdAndAttendeeEmailIgnoreCaseAndStatus(
                                eventId,
                                attendeeEmail,
                                RegistrationStatus.REGISTERED);

        if (alreadyRegistered) {
            throw new IllegalArgumentException(
                    "This email is already registered for this event.");
        }

        // Check capacity & ticket category
        checkEventCapacity(eventId, event);
        TicketCategory category = resolveAndCheckTicketCategory(eventId, ticketCategoryId);

        // Generate cancellation token
        String cancellationToken =
                generateGuestCancellationToken();

        // Create guest registration
        EventRegistration registration = new EventRegistration();

        registration.setEvent(event);
        registration.setAttendee(null);
        registration.setAttendeeName(attendeeName);
        registration.setAttendeeEmail(attendeeEmail);
        registration.setAttendeePhone(
                attendeePhone != null && !attendeePhone.isBlank()
                        ? attendeePhone.trim()
                        : null);
        registration.setTicketCategory(category);
        registration.setStatus(RegistrationStatus.REGISTERED);

        // Store only token hash
        registration.setGuestCancellationTokenHash(
                hashGuestCancellationToken(cancellationToken));

        // Token expires after 24 hours
        registration.setGuestCancellationTokenExpiry(
                LocalDateTime.now().plusHours(24));

        EventRegistration savedRegistration =
                registrationRepository.save(registration);

        // Return registration ID and original token
        return new GuestRegistrationResult(
                savedRegistration.getId(),
                cancellationToken);
    }


    // =====================================================
    // 3. EVENT VALIDATION
    // =====================================================

    private void validateEventForRegistration(Event event) {

        if (event.getStatus() != EventStatus.APPROVED) {
            throw new IllegalArgumentException(
                    "This event is not approved.");
        }

        if (!event.isLandingPagePublished()) {
            throw new IllegalArgumentException(
                    "This event is not published for registration.");
        }

        if (event.isRegistrationsClosed()) {
            throw new IllegalArgumentException(
                    "Registrations for this event are closed.");
        }

        LocalDateTime now = LocalDateTime.now();
        if (event.getRegistrationStartDate() != null
                && now.isBefore(event.getRegistrationStartDate())) {
            throw new IllegalArgumentException(
                    "Registrations have not opened yet.");
        }

        if (event.getRegistrationEndDate() != null
                && now.isAfter(event.getRegistrationEndDate())) {
            throw new IllegalArgumentException(
                    "Registration deadline has passed.");
        }
    }

    private TicketCategory resolveAndCheckTicketCategory(Long eventId, Long ticketCategoryId) {
        List<TicketCategory> activeCategories =
                ticketCategoryRepository.findByEvent_IdAndActiveTrueOrderByIdAsc(eventId);
        if (activeCategories.isEmpty()) {
            return null;
        }
        if (ticketCategoryId == null) {
            throw new IllegalArgumentException("Please select a ticket category.");
        }
        TicketCategory category = ticketCategoryRepository.findById(ticketCategoryId)
                .orElseThrow(() -> new IllegalArgumentException("Selected ticket category not found."));
        if (!category.getEvent().getId().equals(eventId) || !category.isActive()) {
            throw new IllegalArgumentException("Selected ticket category is not available for this event.");
        }
        long used = registrationRepository.countByTicketCategory_IdAndStatus(
                ticketCategoryId, RegistrationStatus.REGISTERED);
        if (used >= category.getQuantity()) {
            throw new IllegalArgumentException(
                    "Sorry, " + category.getName() + " tickets are sold out.");
        }
        return category;
    }

    private void validateOptionalPhone(String phone) {
        if (phone != null && !phone.isBlank()
                && !phone.trim().matches("^[+0-9()\\-\\s]{7,20}$")) {
            throw new IllegalArgumentException("Please enter a valid phone number.");
        }
    }


    // =====================================================
    // 4. EVENT CAPACITY VALIDATION
    // =====================================================

    private void checkEventCapacity(Long eventId, Event event) {

        long registeredCount =
                registrationRepository.countByEvent_IdAndStatus(
                        eventId,
                        RegistrationStatus.REGISTERED);

        if (registeredCount >= event.getCapacity()) {
            throw new IllegalArgumentException(
                    "Sorry, this event is full.");
        }
    }


    // =====================================================
    // 5. CANCEL LOGGED-IN ATTENDEE REGISTRATION
    // =====================================================

    @Transactional
    public void cancelRegistration(
            Long registrationId,
            Long attendeeId) {

        EventRegistration registration = registrationRepository
                .findById(registrationId)
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Registration not found."));

        // Guest cannot use attendee cancellation endpoint
        if (registration.getAttendee() == null) {
            throw new SecurityException(
                    "Guest registrations cannot be cancelled using this account endpoint.");
        }

        // Verify ownership
        if (attendeeId == null
                || !registration.getAttendee().getId()
                        .equals(attendeeId)) {

            throw new SecurityException(
                    "You cannot cancel this registration.");
        }

        if (registration.getStatus()
                == RegistrationStatus.CANCELLED) {

            throw new IllegalArgumentException(
                    "Registration is already cancelled.");
        }

        registration.setStatus(RegistrationStatus.CANCELLED);

        registrationRepository.save(registration);
    }


    // =====================================================
    // 6. VALIDATE GUEST CANCELLATION TOKEN
    // =====================================================

    @Transactional(readOnly = true)
    public EventRegistration validateGuestCancellationToken(
            Long registrationId,
            String token) {

        EventRegistration registration = registrationRepository
                .findById(registrationId)
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Registration not found."));

        if (registration.getAttendee() != null) {
            throw new SecurityException(
                    "This is not a guest registration.");
        }

        if (registration.getStatus()
                != RegistrationStatus.REGISTERED) {

            throw new IllegalArgumentException(
                    "This registration is already cancelled.");
        }

        if (token == null || token.trim().isEmpty()
                || registration.getGuestCancellationTokenHash() == null) {

            throw new SecurityException(
                    "Invalid cancellation token.");
        }

        LocalDateTime expiry =
                registration.getGuestCancellationTokenExpiry();

        if (expiry == null || !expiry.isAfter(LocalDateTime.now())) {
            throw new SecurityException(
                    "Cancellation link has expired.");
        }

        String submittedHash =
                hashGuestCancellationToken(token);

        boolean valid = MessageDigest.isEqual(
                submittedHash.getBytes(StandardCharsets.UTF_8),
                registration.getGuestCancellationTokenHash()
                        .getBytes(StandardCharsets.UTF_8));

        if (!valid) {
            throw new SecurityException(
                    "Invalid cancellation token.");
        }

        return registration;
    }


    // =====================================================
    // 7. CANCEL GUEST REGISTRATION
    // =====================================================

    @Transactional
    public void cancelGuestRegistration(
            Long registrationId,
            String token) {

        EventRegistration registration =
                validateGuestCancellationToken(
                        registrationId, token);

        registration.setStatus(RegistrationStatus.CANCELLED);

        // Invalidate token after cancellation
        registration.setGuestCancellationTokenHash(null);
        registration.setGuestCancellationTokenExpiry(null);

        registrationRepository.save(registration);
    }


    // =====================================================
    // 8. GENERATE SECURE RANDOM TOKEN
    // =====================================================

    private String generateGuestCancellationToken() {

        byte[] tokenBytes = new byte[32];

        SecureRandom secureRandom = new SecureRandom();

        secureRandom.nextBytes(tokenBytes);

        return HexFormat.of().formatHex(tokenBytes);
    }


    // =====================================================
    // 9. HASH CANCELLATION TOKEN
    // =====================================================

    private String hashGuestCancellationToken(String token) {

        try {

            MessageDigest digest =
                    MessageDigest.getInstance("SHA-256");

            byte[] hashBytes = digest.digest(
                    token.getBytes(StandardCharsets.UTF_8));

            return HexFormat.of().formatHex(hashBytes);

        } catch (Exception exception) {

            throw new IllegalStateException(
                    "Unable to generate cancellation token hash.",
                    exception);
        }
    }


    // =====================================================
    // 10. GET ATTENDEE REGISTRATIONS
    // =====================================================

    @Transactional(readOnly = true)
    public List<EventRegistration> getMyRegistrations(
            Long attendeeId) {

        return registrationRepository
                .findByAttendee_IdOrderByRegisteredAtDesc(
                        attendeeId);
    }


    // =====================================================
    // 11. GET EVENT REGISTRATIONS FOR ORGANIZER
    // =====================================================

    @Transactional(readOnly = true)
    public List<EventRegistration> getEventRegistrations(
            Long eventId,
            Long organizerId) {

        Event event = eventRepository.findById(eventId)
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Event not found."));

        if (!event.getOrganizer().getId().equals(organizerId)) {
            throw new SecurityException(
                    "You cannot view registrations for this event.");
        }

        return registrationRepository
                .findByEvent_IdOrderByRegisteredAtDesc(eventId);
    }

    @Transactional(readOnly = true)
    public List<EventRegistration> searchEventRegistrations(
            Long eventId,
            Long organizerId,
            String keyword,
            Long ticketCategoryId,
            String regDate) {

        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new IllegalArgumentException("Event not found."));
        if (!event.getOrganizer().getId().equals(organizerId)) {
            throw new SecurityException("You cannot view registrations for this event.");
        }

        String cleanKeyword = (keyword != null && !keyword.isBlank()) ? keyword.trim() : null;
        LocalDateTime fromDate = null;
        LocalDateTime toDate = null;
        if (regDate != null && !regDate.isBlank()) {
            LocalDate date = LocalDate.parse(regDate.trim());
            fromDate = date.atStartOfDay();
            toDate = date.plusDays(1).atStartOfDay().minusNanos(1);
        }

        return registrationRepository.searchParticipants(
                eventId, cleanKeyword, ticketCategoryId, fromDate, toDate, null);
    }


    // =====================================================
    // 12. GET REGISTRATION DETAILS FOR ORGANIZER
    // =====================================================

    @Transactional(readOnly = true)
    public EventRegistration getRegistrationForOrganizer(
            Long registrationId,
            Long organizerId) {

        EventRegistration registration = registrationRepository
                .findById(registrationId)
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Registration not found."));

        if (!registration.getEvent().getOrganizer()
                .getId().equals(organizerId)) {

            throw new SecurityException(
                    "You cannot view this registration.");
        }

        return registration;
    }
}
