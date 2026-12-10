package com.eventhub.service;

import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.eventhub.entity.Event;
import com.eventhub.entity.RegistrationStatus;
import com.eventhub.entity.TicketCategory;
import com.eventhub.repository.EventRegistrationRepository;
import com.eventhub.repository.EventRepository;
import com.eventhub.repository.TicketCategoryRepository;

@Service
public class TicketCategoryService {

    private final TicketCategoryRepository ticketCategoryRepository;
    private final EventRepository eventRepository;
    private final EventRegistrationRepository registrationRepository;

    public TicketCategoryService(
            TicketCategoryRepository ticketCategoryRepository,
            EventRepository eventRepository,
            EventRegistrationRepository registrationRepository) {
        this.ticketCategoryRepository = ticketCategoryRepository;
        this.eventRepository = eventRepository;
        this.registrationRepository = registrationRepository;
    }

    @Transactional(readOnly = true)
    public List<TicketCategory> getEventTickets(Long eventId) {
        return ticketCategoryRepository.findByEvent_IdOrderByIdAsc(eventId);
    }

    @Transactional(readOnly = true)
    public List<TicketCategory> getActiveEventTickets(Long eventId) {
        return ticketCategoryRepository.findByEvent_IdAndActiveTrueOrderByIdAsc(eventId);
    }

    /**
     * Returns remaining seat count per ticket category ID for display on public and organizer views.
     */
    @Transactional(readOnly = true)
    public Map<Long, Long> getRemainingSeatsByCategory(Long eventId) {
        List<TicketCategory> categories = ticketCategoryRepository.findByEvent_IdOrderByIdAsc(eventId);
        Map<Long, Long> remainingMap = new LinkedHashMap<>();
        for (TicketCategory cat : categories) {
            long used = registrationRepository.countByTicketCategory_IdAndStatus(
                    cat.getId(), RegistrationStatus.REGISTERED);
            remainingMap.put(cat.getId(), Math.max(0L, cat.getQuantity() - used));
        }
        return remainingMap;
    }

    @Transactional(readOnly = true)
    public Map<Long, Long> getUsedSeatsByCategory(Long eventId) {
        List<TicketCategory> categories = ticketCategoryRepository.findByEvent_IdOrderByIdAsc(eventId);
        Map<Long, Long> usedMap = new LinkedHashMap<>();
        for (TicketCategory cat : categories) {
            long used = registrationRepository.countByTicketCategory_IdAndStatus(
                    cat.getId(), RegistrationStatus.REGISTERED);
            usedMap.put(cat.getId(), used);
        }
        return usedMap;
    }

    @Transactional
    public TicketCategory addTicketCategory(
            Long eventId,
            Long organizerId,
            String name,
            String description,
            Integer quantity) {

        Event event = getOwnedEvent(eventId, organizerId);
        validateCategoryInputs(name, quantity);

        TicketCategory category = new TicketCategory();
        category.setEvent(event);
        category.setName(name.trim());
        category.setDescription(description != null ? description.trim() : null);
        category.setQuantity(quantity);
        category.setActive(true);
        return ticketCategoryRepository.save(category);
    }

    @Transactional
    public TicketCategory updateTicketCategory(
            Long eventId,
            Long ticketId,
            Long organizerId,
            String name,
            String description,
            Integer quantity,
            boolean active) {

        getOwnedEvent(eventId, organizerId);
        validateCategoryInputs(name, quantity);

        TicketCategory category = ticketCategoryRepository.findById(ticketId)
                .orElseThrow(() -> new IllegalArgumentException("Ticket category not found."));
        if (!category.getEvent().getId().equals(eventId)) {
            throw new IllegalArgumentException("Ticket category does not belong to this event.");
        }

        long used = registrationRepository.countByTicketCategory_IdAndStatus(
                ticketId, RegistrationStatus.REGISTERED);
        if (quantity < used) {
            throw new IllegalArgumentException(
                    "Quantity cannot be less than already registered attendees (" + used + ").");
        }

        category.setName(name.trim());
        category.setDescription(description != null ? description.trim() : null);
        category.setQuantity(quantity);
        category.setActive(active);
        return ticketCategoryRepository.save(category);
    }

    @Transactional
    public void deleteTicketCategory(Long eventId, Long ticketId, Long organizerId) {
        getOwnedEvent(eventId, organizerId);
        TicketCategory category = ticketCategoryRepository.findById(ticketId)
                .orElseThrow(() -> new IllegalArgumentException("Ticket category not found."));
        if (!category.getEvent().getId().equals(eventId)) {
            throw new IllegalArgumentException("Ticket category does not belong to this event.");
        }
        long used = registrationRepository.countByTicketCategory_IdAndStatus(
                ticketId, RegistrationStatus.REGISTERED);
        if (used > 0) {
            throw new IllegalArgumentException(
                    "Cannot delete a ticket category that already has registrations. Deactivate it instead.");
        }
        ticketCategoryRepository.delete(category);
    }

    @Transactional
    public void updateCapacityAndWindow(
            Long eventId,
            Long organizerId,
            Integer capacity,
            String registrationStartDate,
            String registrationEndDate,
            boolean registrationsClosed) {

        Event event = getOwnedEvent(eventId, organizerId);
        if (capacity == null || capacity < 1) {
            throw new IllegalArgumentException("Maximum capacity must be at least 1.");
        }

        LocalDateTime start = (registrationStartDate != null && !registrationStartDate.isBlank())
                ? LocalDateTime.parse(registrationStartDate.trim())
                : null;
        LocalDateTime end = (registrationEndDate != null && !registrationEndDate.isBlank())
                ? LocalDateTime.parse(registrationEndDate.trim())
                : null;
        if (start != null && end != null && end.isBefore(start)) {
            throw new IllegalArgumentException(
                    "Registration end date must be after start date.");
        }

        event.setCapacity(capacity);
        event.setRegistrationStartDate(start);
        event.setRegistrationEndDate(end);
        event.setRegistrationsClosed(registrationsClosed);
        eventRepository.save(event);
    }

    private Event getOwnedEvent(Long eventId, Long organizerId) {
        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new IllegalArgumentException("Event not found."));
        if (!event.getOrganizer().getId().equals(organizerId)) {
            throw new IllegalArgumentException("You do not have permission to manage this event.");
        }
        return event;
    }

    private void validateCategoryInputs(String name, Integer quantity) {
        if (name == null || name.isBlank()) {
            throw new IllegalArgumentException("Ticket category name is required.");
        }
        if (quantity == null || quantity < 1) {
            throw new IllegalArgumentException("Ticket quantity must be at least 1.");
        }
    }
}
