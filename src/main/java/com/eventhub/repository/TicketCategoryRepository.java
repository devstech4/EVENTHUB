package com.eventhub.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.eventhub.entity.TicketCategory;

public interface TicketCategoryRepository
        extends JpaRepository<TicketCategory, Long> {

    List<TicketCategory> findByEvent_IdOrderByIdAsc(Long eventId);

    List<TicketCategory> findByEvent_IdAndActiveTrueOrderByIdAsc(Long eventId);
}
