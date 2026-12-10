package com.eventhub.service;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.eventhub.entity.Event;
import com.eventhub.entity.EventLandingSection;
import com.eventhub.repository.EventLandingSectionRepository;
import com.eventhub.repository.EventRepository;

@Service
public class LandingPageService {

    private final EventLandingSectionRepository sectionRepository;
    private final EventRepository eventRepository;

    public LandingPageService(
            EventLandingSectionRepository sectionRepository,
            EventRepository eventRepository) {
        this.sectionRepository = sectionRepository;
        this.eventRepository = eventRepository;
    }

    @Transactional(readOnly = true)
    public List<EventLandingSection> getSections(Long eventId) {
        return sectionRepository.findByEvent_IdOrderByDisplayOrderAscIdAsc(eventId);
    }

    @Transactional(readOnly = true)
    public List<EventLandingSection> getVisibleSections(Long eventId) {
        return sectionRepository.findByEvent_IdAndVisibleTrueOrderByDisplayOrderAscIdAsc(eventId);
    }

    @Transactional
    public EventLandingSection addSection(
            Long eventId,
            Long organizerId,
            String sectionType,
            String title,
            String content) {

        Event event = getOwnedEvent(eventId, organizerId);
        if (title == null || title.isBlank() || content == null || content.isBlank()) {
            throw new IllegalArgumentException("Section title and content are required.");
        }

        List<EventLandingSection> existing = getSections(eventId);
        int nextOrder = existing.isEmpty()
                ? 1
                : existing.get(existing.size() - 1).getDisplayOrder() + 1;

        EventLandingSection section = new EventLandingSection();
        section.setEvent(event);
        section.setSectionType(
                sectionType != null && !sectionType.isBlank()
                        ? sectionType.trim().toUpperCase()
                        : "CUSTOM");
        section.setTitle(title.trim());
        section.setContent(content.trim());
        section.setDisplayOrder(nextOrder);
        section.setVisible(true);
        return sectionRepository.save(section);
    }

    @Transactional
    public EventLandingSection updateSection(
            Long eventId,
            Long sectionId,
            Long organizerId,
            String sectionType,
            String title,
            String content,
            boolean visible) {

        getOwnedEvent(eventId, organizerId);
        EventLandingSection section = getOwnedSection(eventId, sectionId);
        if (title == null || title.isBlank() || content == null || content.isBlank()) {
            throw new IllegalArgumentException("Section title and content are required.");
        }
        if (sectionType != null && !sectionType.isBlank()) {
            section.setSectionType(sectionType.trim().toUpperCase());
        }
        section.setTitle(title.trim());
        section.setContent(content.trim());
        section.setVisible(visible);
        return sectionRepository.save(section);
    }

    @Transactional
    public void deleteSection(Long eventId, Long sectionId, Long organizerId) {
        getOwnedEvent(eventId, organizerId);
        EventLandingSection section = getOwnedSection(eventId, sectionId);
        sectionRepository.delete(section);
    }

    @Transactional
    public void moveSection(Long eventId, Long sectionId, Long organizerId, String direction) {
        getOwnedEvent(eventId, organizerId);
        List<EventLandingSection> sections = getSections(eventId);
        int index = -1;
        for (int i = 0; i < sections.size(); i++) {
            if (sections.get(i).getId().equals(sectionId)) {
                index = i;
                break;
            }
        }
        if (index < 0) {
            throw new IllegalArgumentException("Section not found.");
        }

        int targetIndex = "up".equalsIgnoreCase(direction) ? index - 1 : index + 1;
        if (targetIndex < 0 || targetIndex >= sections.size()) {
            return;
        }

        EventLandingSection current = sections.get(index);
        EventLandingSection swapWith = sections.get(targetIndex);
        sections.set(index, swapWith);
        sections.set(targetIndex, current);
        persistNormalizedOrders(sections);
    }

    @Transactional
    public void reorderSections(Long eventId, Long organizerId, List<Long> orderedIds) {
        getOwnedEvent(eventId, organizerId);
        if (orderedIds == null || orderedIds.isEmpty()) {
            return;
        }
        List<EventLandingSection> sections = getSections(eventId);
        int order = 1;
        for (Long id : orderedIds) {
            for (EventLandingSection section : sections) {
                if (section.getId().equals(id)) {
                    section.setDisplayOrder(order++);
                    sectionRepository.save(section);
                    break;
                }
            }
        }
    }

    private void persistNormalizedOrders(List<EventLandingSection> sections) {
        for (int i = 0; i < sections.size(); i++) {
            sections.get(i).setDisplayOrder(i + 1);
            sectionRepository.save(sections.get(i));
        }
    }

    private Event getOwnedEvent(Long eventId, Long organizerId) {
        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new IllegalArgumentException("Event not found."));
        if (!event.getOrganizer().getId().equals(organizerId)) {
            throw new IllegalArgumentException("You do not have permission to edit this landing page.");
        }
        return event;
    }

    private EventLandingSection getOwnedSection(Long eventId, Long sectionId) {
        EventLandingSection section = sectionRepository.findById(sectionId)
                .orElseThrow(() -> new IllegalArgumentException("Section not found."));
        if (!section.getEvent().getId().equals(eventId)) {
            throw new IllegalArgumentException("Section does not belong to this event.");
        }
        return section;
    }
}
