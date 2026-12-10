
package com.eventhub.controller;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.time.format.DateTimeFormatter;
import java.util.List;

import org.springframework.http.HttpHeaders;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

import com.eventhub.entity.Event;
import com.eventhub.entity.EventRegistration;
import com.eventhub.entity.User;
import com.eventhub.repository.EventRegistrationRepository;
import com.eventhub.repository.EventRepository;
import com.eventhub.repository.UserRepository;

import jakarta.servlet.http.HttpServletResponse;

@Controller
public class RegistrationExportController {

    private final EventRepository eventRepository;
    private final EventRegistrationRepository registrationRepository;
    private final UserRepository userRepository;

    private static final DateTimeFormatter DATE_FORMAT =
            DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

    public RegistrationExportController(
            EventRepository eventRepository,
            EventRegistrationRepository registrationRepository,
            UserRepository userRepository) {

        this.eventRepository = eventRepository;
        this.registrationRepository = registrationRepository;
        this.userRepository = userRepository;
    }

    @GetMapping("/organization/events/{eventId}/registrations/export")
    public void exportParticipants(
            @PathVariable Long eventId,
            Authentication authentication,
            HttpServletResponse response) throws IOException {

        if (authentication == null
                || !authentication.isAuthenticated()
                || "anonymousUser".equals(authentication.getPrincipal())) {

            response.sendError(
                    HttpServletResponse.SC_UNAUTHORIZED,
                    "Please log in first."
            );
            return;
        }

        // Find logged-in organizer
        User organizer = userRepository
                .findByEmail(authentication.getName())
                .orElse(null);

        if (organizer == null) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "User account not found."
            );
            return;
        }

        // Find event
        Event event = eventRepository.findById(eventId).orElse(null);

        if (event == null) {
            response.sendError(
                    HttpServletResponse.SC_NOT_FOUND,
                    "Event not found."
            );
            return;
        }

        // Verify event ownership
        if (event.getOrganizer() == null
                || !event.getOrganizer().getId().equals(organizer.getId())) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "You cannot export participants for this event."
            );
            return;
        }

        // Fetch registrations
        List<EventRegistration> registrations =
                registrationRepository
                        .findByEvent_IdOrderByRegisteredAtDesc(eventId);

        // Prepare CSV response
        response.setContentType("text/csv; charset=UTF-8");
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());

        response.setHeader(
                HttpHeaders.CONTENT_DISPOSITION,
                "attachment; filename=\"event-participants-" + eventId + ".csv\""
        );

        StringBuilder csv = new StringBuilder();

        // UTF-8 BOM for Excel
        csv.append('\uFEFF');

        csv.append("Registration ID,")
           .append("Registration Code,")
           .append("Participant Name,")
           .append("Participant Email,")
           .append("Phone,")
           .append("Ticket Category,")
           .append("Registration Status,")
           .append("Registration Date\n");

        for (EventRegistration registration : registrations) {

            String participantName = "";
            String participantEmail = "";

            // Registered user
            if (registration.getAttendee() != null) {

                User attendee = registration.getAttendee();

                // IMPORTANT:
                // This assumes User.java contains getName() and getEmail().
                participantName = attendee.getFullName();
                participantEmail = attendee.getEmail();

            } else {

                // Guest participant
                participantName = registration.getAttendeeName();
                participantEmail = registration.getAttendeeEmail();
            }

            String registrationDate = "";

            if (registration.getRegisteredAt() != null) {
                registrationDate = registration.getRegisteredAt()
                        .format(DATE_FORMAT);
            }

            String ticketName = registration.getTicketCategory() != null
                    ? registration.getTicketCategory().getName()
                    : "General";

            csv.append(registration.getId()).append(',')
               .append(escapeCsv(registration.getRegistrationCode())).append(',')
               .append(escapeCsv(participantName)).append(',')
               .append(escapeCsv(participantEmail)).append(',')
               .append(escapeCsv(registration.getAttendeePhone())).append(',')
               .append(escapeCsv(ticketName)).append(',')
               .append(escapeCsv(
                       registration.getStatus() == null
                               ? ""
                               : registration.getStatus().name()
               )).append(',')
               .append(escapeCsv(registrationDate))
               .append('\n');
        }

        response.getOutputStream().write(
                csv.toString().getBytes(StandardCharsets.UTF_8)
        );

        response.getOutputStream().flush();
    }

    // Escape CSV values safely
    private String escapeCsv(String value) {

        if (value == null) {
            return "\"\"";
        }

        return "\"" + value.replace("\"", "\"\"") + "\"";
    }
}
