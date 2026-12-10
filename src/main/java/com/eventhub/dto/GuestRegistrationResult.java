
package com.eventhub.dto;

public class GuestRegistrationResult {

    private Long registrationId;
    private String cancellationToken;

    public GuestRegistrationResult(
            Long registrationId,
            String cancellationToken) {

        this.registrationId = registrationId;
        this.cancellationToken = cancellationToken;
    }

    public Long getRegistrationId() {
        return registrationId;
    }

    public void setRegistrationId(Long registrationId) {
        this.registrationId = registrationId;
    }

    public String getCancellationToken() {
        return cancellationToken;
    }

    public void setCancellationToken(String cancellationToken) {
        this.cancellationToken = cancellationToken;
    }
}
