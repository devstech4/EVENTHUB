
package com.eventhub.repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import com.eventhub.entity.EventRegistration;
import com.eventhub.entity.RegistrationStatus;

@Repository
public interface EventRegistrationRepository
        extends JpaRepository<EventRegistration, Long> {
	
	
	
	long countByEvent_Organizer_Id(Long organizerId);

	long countByEvent_Organizer_IdAndStatus(
	        Long organizerId,
	        RegistrationStatus status
	);
	
	long countByStatus(RegistrationStatus status);
	
	

    // Find registration by event and logged-in attendee
    Optional<EventRegistration> findByEvent_IdAndAttendee_Id(
            Long eventId,
            Long attendeeId
    );

    // Check whether logged-in attendee is already registered
    boolean existsByEvent_IdAndAttendee_IdAndStatus(
            Long eventId,
            Long attendeeId,
            RegistrationStatus status
    );

    // Check whether guest email is already registered
    boolean existsByEvent_IdAndAttendeeEmailIgnoreCaseAndStatus(
            Long eventId,
            String attendeeEmail,
            RegistrationStatus status
    );

    long countByEvent_IdAndStatus(
            Long eventId,
            RegistrationStatus status
    );

    long countByTicketCategory_IdAndStatus(
            Long ticketCategoryId,
            RegistrationStatus status
    );

    List<EventRegistration> findTop10ByEvent_Organizer_IdOrderByRegisteredAtDesc(
            Long organizerId
    );

    // Get all registrations of a logged-in attendee
    List<EventRegistration> findByAttendee_IdOrderByRegisteredAtDesc(
            Long attendeeId
    );

    // Get all registrations for an event
    List<EventRegistration> findByEvent_IdOrderByRegisteredAtDesc(
            Long eventId
    );

    // Find guest registration by email and event
    Optional<EventRegistration> findByEvent_IdAndAttendeeEmailIgnoreCase(
            Long eventId,
            String attendeeEmail
    );

    // Find guest registration using cancellation token hash
    Optional<EventRegistration> findByGuestCancellationTokenHash(
            String guestCancellationTokenHash
    );

    // Check whether a guest cancellation token exists
    boolean existsByGuestCancellationTokenHash(
            String guestCancellationTokenHash
    );

    // Delete answers or registrations by event if required
    long countByEvent_Id(Long eventId);
    

    @Query("""
            SELECT r
            FROM EventRegistration r
            LEFT JOIN r.attendee a
            LEFT JOIN r.ticketCategory tc
            WHERE r.event.id = :eventId
            AND (
                :keyword IS NULL
                OR LOWER(COALESCE(a.fullName, r.attendeeName))
                    LIKE LOWER(CONCAT('%', :keyword, '%'))
                OR LOWER(COALESCE(a.email, r.attendeeEmail))
                    LIKE LOWER(CONCAT('%', :keyword, '%'))
                OR LOWER(COALESCE(r.attendeePhone, ''))
                    LIKE LOWER(CONCAT('%', :keyword, '%'))
                OR LOWER(COALESCE(r.registrationCode, ''))
                    LIKE LOWER(CONCAT('%', :keyword, '%'))
            )
            AND (
                :ticketCategoryId IS NULL
                OR tc.id = :ticketCategoryId
            )
            AND (
                :fromDate IS NULL
                OR r.registeredAt >= :fromDate
            )
            AND (
                :toDate IS NULL
                OR r.registeredAt <= :toDate
            )
            AND (
                :status IS NULL
                OR r.status = :status
            )
            ORDER BY r.registeredAt DESC
            """)
        List<EventRegistration> searchParticipants(
                @Param("eventId") Long eventId,
                @Param("keyword") String keyword,
                @Param("ticketCategoryId") Long ticketCategoryId,
                @Param("fromDate") LocalDateTime fromDate,
                @Param("toDate") LocalDateTime toDate,
                @Param("status") RegistrationStatus status
        );

}
