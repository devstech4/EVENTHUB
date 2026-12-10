package com.eventhub.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.eventhub.entity.EventLandingSection;

public interface EventLandingSectionRepository
        extends JpaRepository<EventLandingSection, Long> {

    List<EventLandingSection> findByEvent_IdOrderByDisplayOrderAscIdAsc(Long eventId);

    List<EventLandingSection> findByEvent_IdAndVisibleTrueOrderByDisplayOrderAscIdAsc(Long eventId);
}
