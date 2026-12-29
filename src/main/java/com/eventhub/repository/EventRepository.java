
package com.eventhub.repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import jakarta.persistence.LockModeType;

import com.eventhub.entity.Event;
import com.eventhub.entity.EventStatus;
import com.eventhub.entity.RegistrationStatus;

public interface EventRepository extends JpaRepository<Event, Long> {
	
    long countByOrganizer_Id(Long organizerId);

    long countByOrganizer_IdAndStatus(
            Long organizerId,
            EventStatus status
    );

    long countByOrganizer_IdAndLandingPagePublishedTrue(Long organizerId);

    List<Event> findByOrganizer_IdAndEventDateGreaterThanEqualOrderByEventDateAsc(
            Long organizerId,
            LocalDateTime now
    );

    List<Event> findByOrganizer_IdAndEventDateLessThanOrderByEventDateDesc(
            Long organizerId,
            LocalDateTime now
    );

    List<Event> findTop6ByStatusOrderByEventDateAsc(EventStatus status);

    List<Event> findTop5ByOrderByCreatedAtDesc();

    @Query("""
        SELECT e FROM Event e
        WHERE (:status IS NULL OR e.status = :status)
        AND (
            :keyword IS NULL
            OR LOWER(e.title) LIKE LOWER(CONCAT('%', :keyword, '%'))
            OR LOWER(e.category) LIKE LOWER(CONCAT('%', :keyword, '%'))
            OR LOWER(e.location) LIKE LOWER(CONCAT('%', :keyword, '%'))
        )
        ORDER BY e.createdAt DESC
        """)
    List<Event> searchAdminEvents(
            @Param("keyword") String keyword,
            @Param("status") EventStatus status);
	
	
	long countByStatus(RegistrationStatus status);
	

Optional<Event> findBySlugAndStatusAndLandingPagePublishedTrue(
        String slug,
        EventStatus status
);


long countByStatus(EventStatus status);

   
    List<Event> findAllByOrderByEventDateAsc();

    
    List<Event> findByOrganizer_IdOrderByEventDateAsc(Long organizerId);

    
    List<Event> findByStatusOrderByEventDateAsc(EventStatus status);

    
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT e FROM Event e WHERE e.id = :eventId")
    Optional<Event> findByIdForUpdate(
            @Param("eventId") Long eventId
    );

    
    @Query("""
        SELECT e FROM Event e
        WHERE e.status = :status
        AND (
            :keyword IS NULL
            OR LOWER(e.title) LIKE LOWER(CONCAT('%', :keyword, '%'))
            OR LOWER(e.description) LIKE LOWER(CONCAT('%', :keyword, '%'))
        )
        AND (
            :category IS NULL
            OR e.category = :category
        )
        AND (
            :location IS NULL
            OR LOWER(e.location) LIKE LOWER(CONCAT('%', :location, '%'))
        )
        """)
    List<Event> searchApprovedEvents(
            @Param("status") EventStatus status,
            @Param("keyword") String keyword,
            @Param("category") String category,
            @Param("location") String location,
            Sort sort
    );

    
    @Query("""
        SELECT DISTINCT e.category
        FROM Event e
        WHERE e.status = :status
        ORDER BY e.category
        """)
    List<String> findDistinctCategoriesByStatus(
            @Param("status") EventStatus status
    );
}
