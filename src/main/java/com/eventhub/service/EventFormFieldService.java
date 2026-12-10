
package com.eventhub.service;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.eventhub.dto.EventFormFieldRequest;
import com.eventhub.entity.Event;
import com.eventhub.entity.EventFormField;
import com.eventhub.entity.FormFieldType;
import com.eventhub.repository.EventFormFieldRepository;
import com.eventhub.repository.EventRepository;

@Service
public class EventFormFieldService {

    private final EventFormFieldRepository fieldRepository;
    private final EventRepository eventRepository;

    public EventFormFieldService(
            EventFormFieldRepository fieldRepository,
            EventRepository eventRepository) {

        this.fieldRepository = fieldRepository;
        this.eventRepository = eventRepository;
    }

    // Get all active form fields
    @Transactional(readOnly = true)
    public List<EventFormField> getEventFields(Long eventId) {

        return fieldRepository
                .findByEvent_IdAndActiveTrueOrderByDisplayOrderAsc(eventId);
    }

    // Add a new registration field
    @Transactional
    public EventFormField addField(
            Long eventId,
            EventFormFieldRequest request,
            Long organizerId) {

        Event event = getOwnedEvent(eventId, organizerId);

        validateOptions(request);

        EventFormField field = new EventFormField();

        field.setEvent(event);
        copyRequest(field, request);
        field.setActive(true);

        return fieldRepository.save(field);
    }

    // Update an existing field
    @Transactional
    public EventFormField updateField(
            Long eventId,
            Long fieldId,
            EventFormFieldRequest request,
            Long organizerId) {

        getOwnedEvent(eventId, organizerId);

        EventFormField field = fieldRepository.findById(fieldId)
                .orElseThrow(() ->
                    new IllegalArgumentException("Form field not found"));

        if (!field.getEvent().getId().equals(eventId)) {
            throw new IllegalArgumentException(
                    "This field does not belong to this event");
        }

        validateOptions(request);
        copyRequest(field, request);

        return fieldRepository.save(field);
    }

    // Delete a field
    @Transactional
    public void deleteField(
            Long eventId,
            Long fieldId,
            Long organizerId) {

        getOwnedEvent(eventId, organizerId);

        EventFormField field = fieldRepository.findById(fieldId)
                .orElseThrow(() ->
                    new IllegalArgumentException("Form field not found"));

        if (!field.getEvent().getId().equals(eventId)) {
            throw new IllegalArgumentException(
                    "This field does not belong to this event");
        }

        fieldRepository.delete(field);
    }

    // Check that the event belongs to the logged-in organizer
    private Event getOwnedEvent(Long eventId, Long organizerId) {

        Event event = eventRepository.findById(eventId)
                .orElseThrow(() ->
                    new IllegalArgumentException("Event not found"));

        if (!event.getOrganizer().getId().equals(organizerId)) {
            throw new IllegalArgumentException(
                    "You cannot manage this event's registration form");
        }

        return event;
    }

    // Copy DTO values into entity
    private void copyRequest(
            EventFormField field,
            EventFormFieldRequest request) {

        field.setLabel(request.getLabel().trim());
        field.setFieldType(request.getFieldType());
        field.setRequired(request.isRequired());

        field.setDisplayOrder(
                request.getDisplayOrder() == null
                        ? 0
                        : request.getDisplayOrder()
        );

        field.setOptions(request.getOptions());
    }

    // Validate dropdown, radio and checkbox options
    private void validateOptions(EventFormFieldRequest request) {

        FormFieldType type = request.getFieldType();

        boolean needsOptions =
                type == FormFieldType.DROPDOWN
                || type == FormFieldType.RADIO
                || type == FormFieldType.CHECKBOX;

        if (needsOptions &&
                (request.getOptions() == null
                || request.getOptions().isBlank())) {

            throw new IllegalArgumentException(
                    "Please provide options for this field");
        }

        if (!needsOptions) {
            request.setOptions(null);
        }
    }
}
