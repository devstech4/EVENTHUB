
package com.eventhub.dto;

public class GuestRegistrationEmailEvent {

    private final String attendeeName;
    private final String attendeeEmail;
    private final String eventTitle;
    private final String eventLocation;
    private final Long registrationId;
    private final String cancellationToken;

    public GuestRegistrationEmailEvent(
            String attendeeName,
            String attendeeEmail,
            String eventTitle,
            String eventLocation,
            Long registrationId,
            String cancellationToken) {

        this.attendeeName = attendeeName;
        this.attendeeEmail = attendeeEmail;
        this.eventTitle = eventTitle;
        this.eventLocation = eventLocation;
        this.registrationId = registrationId;
        this.cancellationToken = cancellationToken;
    }

    public String getAttendeeName() {
        return attendeeName;
    }

    public String getAttendeeEmail() {
        return attendeeEmail;
    }

    public String getEventTitle() {
        return eventTitle;
    }

    public String getEventLocation() {
        return eventLocation;
    }

    public Long getRegistrationId() {
        return registrationId;
    }

    public String getCancellationToken() {
        return cancellationToken;
    }
}
