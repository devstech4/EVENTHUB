
package com.eventhub.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.eventhub.entity.EventFormField;

public interface EventFormFieldRepository
        extends JpaRepository<EventFormField, Long> {

    List<EventFormField> findByEvent_IdAndActiveTrueOrderByDisplayOrderAsc(
            Long eventId
    );

    List<EventFormField> findByEvent_IdOrderByDisplayOrderAsc(
            Long eventId
    );

    void deleteByEvent_IdAndId(Long eventId, Long id);
}
