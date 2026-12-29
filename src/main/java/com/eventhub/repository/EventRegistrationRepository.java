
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
	
	

    
    Optional<EventRegistration> findByEvent_IdAndAttendee_Id(
            Long eventId,
            Long attendeeId
    );

    
    boolean existsByEvent_IdAndAttendee_IdAndStatus(
            Long eventId,
            Long attendeeId,
            RegistrationStatus status
    );

   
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

    @Query("""
        SELECT r FROM EventRegistration r
        LEFT JOIN r.attendee a
        LEFT JOIN r.event e
        WHERE (:eventId IS NULL OR e.id = :eventId)
        AND (:status IS NULL OR r.status = :status)
        AND (
            :keyword IS NULL
            OR LOWER(COALESCE(a.fullName, r.attendeeName)) LIKE LOWER(CONCAT('%', :keyword, '%'))
            OR LOWER(COALESCE(a.email, r.attendeeEmail)) LIKE LOWER(CONCAT('%', :keyword, '%'))
            OR LOWER(COALESCE(r.registrationCode, '')) LIKE LOWER(CONCAT('%', :keyword, '%'))
            OR LOWER(COALESCE(e.title, '')) LIKE LOWER(CONCAT('%', :keyword, '%'))
        )
        ORDER BY r.registeredAt DESC
        """)
    List<EventRegistration> searchAdminRegistrations(
            @Param("keyword") String keyword,
            @Param("eventId") Long eventId,
            @Param("status") RegistrationStatus status);

   
    List<EventRegistration> findByAttendee_IdOrderByRegisteredAtDesc(
            Long attendeeId
    );

    
    List<EventRegistration> findByEvent_IdOrderByRegisteredAtDesc(
            Long eventId
    );

    
    Optional<EventRegistration> findByEvent_IdAndAttendeeEmailIgnoreCase(
            Long eventId,
            String attendeeEmail
    );

   
    Optional<EventRegistration> findByGuestCancellationTokenHash(
            String guestCancellationTokenHash
    );

    
    boolean existsByGuestCancellationTokenHash(
            String guestCancellationTokenHash
    );

    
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
