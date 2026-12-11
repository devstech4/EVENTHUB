
package com.eventhub.entity;

import java.time.LocalDateTime;
import java.util.UUID;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

@Entity
@Table(
    name = "event_registrations",
    uniqueConstraints = {
        @UniqueConstraint(
            name = "uk_event_attendee",
            columnNames = {"event_id", "attendee_id"}
        )
    }
)
public class EventRegistration {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "event_id", nullable = false)
    private Event event;

   
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "attendee_id", nullable = true)
    private User attendee;

    
    @Column(name = "attendee_name", length = 150)
    private String attendeeName;

    @Column(name = "attendee_email", length = 150)
    private String attendeeEmail;

    @Column(name = "attendee_phone", length = 30)
    private String attendeePhone;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "ticket_category_id")
    private TicketCategory ticketCategory;

    @Column(name = "registration_code", unique = true, length = 40)
    private String registrationCode;

   
    @Column(nullable = false, length = 30)
    private RegistrationStatus status;

    
    @Column(nullable = false)
    private LocalDateTime registeredAt;

   
    @Column(name = "guest_cancellation_token_hash", length = 64)
    private String guestCancellationTokenHash;

    
    @Column(name = "guest_cancellation_token_expiry")
    private LocalDateTime guestCancellationTokenExpiry;


    
    @PrePersist
    public void prePersist() {

        if (registeredAt == null) {
            registeredAt = LocalDateTime.now();
        }

        if (status == null) {
            status = RegistrationStatus.REGISTERED;
        }

        if (registrationCode == null || registrationCode.isBlank()) {
            registrationCode = "EH-" + UUID.randomUUID().toString()
                    .substring(0, 8).toUpperCase();
        }
    }


    

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Event getEvent() {
        return event;
    }

    public void setEvent(Event event) {
        this.event = event;
    }

    public User getAttendee() {
        return attendee;
    }

    public void setAttendee(User attendee) {
        this.attendee = attendee;
    }

    public String getAttendeeName() {
        return attendeeName;
    }

    public void setAttendeeName(String attendeeName) {
        this.attendeeName = attendeeName;
    }

    public String getAttendeeEmail() {
        return attendeeEmail;
    }

    public void setAttendeeEmail(String attendeeEmail) {
        this.attendeeEmail = attendeeEmail;
    }

    public RegistrationStatus getStatus() {
        return status;
    }

    public void setStatus(RegistrationStatus status) {
        this.status = status;
    }

    public LocalDateTime getRegisteredAt() {
        return registeredAt;
    }

    public void setRegisteredAt(LocalDateTime registeredAt) {
        this.registeredAt = registeredAt;
    }

    public String getGuestCancellationTokenHash() {
        return guestCancellationTokenHash;
    }

    public void setGuestCancellationTokenHash(
            String guestCancellationTokenHash) {
        this.guestCancellationTokenHash = guestCancellationTokenHash;
    }

    public LocalDateTime getGuestCancellationTokenExpiry() {
        return guestCancellationTokenExpiry;
    }

    public void setGuestCancellationTokenExpiry(
            LocalDateTime guestCancellationTokenExpiry) {
        this.guestCancellationTokenExpiry = guestCancellationTokenExpiry;
    }

    public String getAttendeePhone() {
        return attendeePhone;
    }

    public void setAttendeePhone(String attendeePhone) {
        this.attendeePhone = attendeePhone;
    }

    public TicketCategory getTicketCategory() {
        return ticketCategory;
    }

    public void setTicketCategory(TicketCategory ticketCategory) {
        this.ticketCategory = ticketCategory;
    }

    public String getRegistrationCode() {
        return registrationCode;
    }

    public void setRegistrationCode(String registrationCode) {
        this.registrationCode = registrationCode;
    }
}
