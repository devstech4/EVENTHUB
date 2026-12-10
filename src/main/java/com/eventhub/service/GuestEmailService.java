
package com.eventhub.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;

import com.eventhub.dto.GuestRegistrationEmailEvent;

@Service
public class GuestEmailService {

    private final JavaMailSender mailSender;

    @Value("${spring.mail.username:}")
    private String senderEmail;

    @Value("${app.base-url:http://localhost:8080/EventHub}")
    private String baseUrl;

    public GuestEmailService(JavaMailSender mailSender) {
        this.mailSender = mailSender;
    }

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void sendRegistrationConfirmation(
            GuestRegistrationEmailEvent event) {

        if (senderEmail == null || senderEmail.isBlank()) {
            System.out.println(
                    "Skipping confirmation email (MAIL_USERNAME not configured) for registration #"
                    + event.getRegistrationId());
            return;
        }

        SimpleMailMessage message = new SimpleMailMessage();

        message.setFrom(senderEmail);
        message.setTo(event.getAttendeeEmail());

        message.setSubject(
                "Registration Confirmed - " + event.getEventTitle());

        StringBuilder body = new StringBuilder();
        body.append("Hello ").append(event.getAttendeeName()).append(",\n\n")
            .append("Your EventHub registration was successful!\n\n")
            .append("Event: ").append(event.getEventTitle()).append("\n")
            .append("Location: ").append(event.getEventLocation()).append("\n")
            .append("Registration ID: ").append(event.getRegistrationId()).append("\n\n");

        if (event.getCancellationToken() != null && !event.getCancellationToken().isBlank()) {
            String cancellationLink = baseUrl
                    + "/guest/cancel-registration/"
                    + event.getRegistrationId()
                    + "?token="
                    + event.getCancellationToken();
            body.append("To cancel your registration, use this secure link within 24 hours:\n")
                .append(cancellationLink).append("\n\n");
        }

        body.append("Thank you for registering with EventHub.");
        message.setText(body.toString());

        try {
            mailSender.send(message);
        } catch (Exception exception) {
            // Registration is already committed.
            // Do not pretend the registration failed because email failed.
            System.err.println(
                    "Confirmation email could not be sent: "
                    + exception.getMessage());
        }
    }
}
