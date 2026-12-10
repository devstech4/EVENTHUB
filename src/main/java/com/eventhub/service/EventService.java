package com.eventhub.service;

import java.time.LocalDateTime;
import java.util.List;

import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.eventhub.dto.EventLandingPageRequest;
import com.eventhub.dto.EventRequest;
import com.eventhub.entity.Event;
import com.eventhub.entity.EventLandingSection;
import com.eventhub.entity.EventStatus;
import com.eventhub.entity.TicketCategory;
import com.eventhub.entity.User;
import com.eventhub.repository.EventLandingSectionRepository;
import com.eventhub.repository.EventRepository;
import com.eventhub.repository.TicketCategoryRepository;

@Service
public class EventService {

    private final EventRepository eventRepository;
    private final EventLandingSectionRepository sectionRepository;
    private final TicketCategoryRepository ticketCategoryRepository;

    public EventService(
            EventRepository eventRepository,
            EventLandingSectionRepository sectionRepository,
            TicketCategoryRepository ticketCategoryRepository) {
        this.eventRepository = eventRepository;
        this.sectionRepository = sectionRepository;
        this.ticketCategoryRepository = ticketCategoryRepository;
    }

    @Transactional(readOnly = true)
    public List<Event> getAllEvents() {
        return eventRepository.findByStatusOrderByEventDateAsc(EventStatus.APPROVED);
    }

    @Transactional(readOnly = true)
    public List<Event> getOrganizerEvents(Long organizerId) {
        return eventRepository.findByOrganizer_IdOrderByEventDateAsc(organizerId);
    }

    @Transactional(readOnly = true)
    public Event getEventById(Long id) {
        return eventRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Event not found"));
    }

    @Transactional
    public Event createEvent(EventRequest request, User organizer) {
        Event event = new Event();
        copyRequestToEvent(request, event);
        event.setOrganizer(organizer);
        event.setStatus(EventStatus.APPROVED);
        event.setLandingPagePublished(true);
        if (event.getHeroHeading() == null || event.getHeroHeading().isBlank()) {
            event.setHeroHeading(event.getTitle());
        }

        Event saved = eventRepository.save(event);
        saved.setSlug(generateSlug(saved.getTitle(), saved.getId()));
        saved = eventRepository.save(saved);

        seedDefaultSections(saved);
        seedDefaultTicketCategory(saved);
        return saved;
    }

    @Transactional
    public Event updateEvent(Long id, EventRequest request, Long organizerId) {
        Event event = getEventById(id);
        if (!event.getOrganizer().getId().equals(organizerId)) {
            throw new IllegalArgumentException("You cannot edit this event");
        }

        copyRequestToEvent(request, event);
        if (event.getSlug() == null || event.getSlug().isBlank()) {
            event.setSlug(generateSlug(event.getTitle(), event.getId()));
        }
        return eventRepository.save(event);
    }

    @Transactional
    public void deleteEvent(Long id, Long organizerId) {
        Event event = getEventById(id);
        if (!event.getOrganizer().getId().equals(organizerId)) {
            throw new IllegalArgumentException("You cannot delete this event");
        }
        eventRepository.delete(event);
    }

    @Transactional
    public boolean togglePublish(Long eventId, Long organizerId) {
        Event event = getOrganizerLandingPage(eventId, organizerId);
        boolean next = !event.isLandingPagePublished();
        if (next && event.getStatus() != EventStatus.APPROVED) {
            throw new IllegalArgumentException("Only approved events can be published.");
        }
        if (event.getSlug() == null || event.getSlug().isBlank()) {
            event.setSlug(generateSlug(event.getTitle(), event.getId()));
        }
        event.setLandingPagePublished(next);
        eventRepository.save(event);
        return next;
    }

    @Transactional
    public boolean toggleRegistrationsClosed(Long eventId, Long organizerId) {
        Event event = getOrganizerLandingPage(eventId, organizerId);
        boolean next = !event.isRegistrationsClosed();
        event.setRegistrationsClosed(next);
        eventRepository.save(event);
        return next;
    }

    private void copyRequestToEvent(EventRequest request, Event event) {
        LocalDateTime eventDate = LocalDateTime.parse(request.getEventDate());
        if (!eventDate.isAfter(LocalDateTime.now())) {
            throw new IllegalArgumentException("Event date must be in the future");
        }

        event.setTitle(request.getTitle().trim());
        event.setDescription(request.getDescription().trim());
        event.setCategory(request.getCategory().trim());
        event.setLocation(request.getLocation().trim());
        event.setEventDate(eventDate);
        event.setCapacity(request.getCapacity());

        event.setStartTime(cleanValue(request.getStartTime()));
        event.setEndTime(cleanValue(request.getEndTime()));
        event.setEventMode(
                cleanValue(request.getEventMode()) != null
                        ? request.getEventMode().trim().toUpperCase()
                        : "OFFLINE");
        event.setOrganizerInformation(cleanValue(request.getOrganizerInformation()));
        event.setContactEmail(cleanValue(request.getContactEmail()));
        event.setContactPhone(cleanValue(request.getContactPhone()));

        if (cleanValue(request.getRegistrationStartDate()) != null) {
            event.setRegistrationStartDate(
                    LocalDateTime.parse(request.getRegistrationStartDate().trim()));
        } else {
            event.setRegistrationStartDate(null);
        }

        if (cleanValue(request.getRegistrationEndDate()) != null) {
            LocalDateTime regEnd = LocalDateTime.parse(request.getRegistrationEndDate().trim());
            if (event.getRegistrationStartDate() != null
                    && regEnd.isBefore(event.getRegistrationStartDate())) {
                throw new IllegalArgumentException(
                        "Registration end date must be after registration start date.");
            }
            event.setRegistrationEndDate(regEnd);
        } else {
            event.setRegistrationEndDate(null);
        }

        if (cleanValue(request.getBannerImageUrl()) != null) {
            event.setBannerImageUrl(request.getBannerImageUrl().trim());
        }
        if (cleanValue(request.getEventLogoUrl()) != null) {
            event.setEventLogoUrl(request.getEventLogoUrl().trim());
        }
    }

    private void seedDefaultSections(Event event) {
        if (!sectionRepository.findByEvent_IdOrderByDisplayOrderAscIdAsc(event.getId()).isEmpty()) {
            return;
        }
        EventLandingSection about = new EventLandingSection();
        about.setEvent(event);
        about.setSectionType("ABOUT");
        about.setTitle("About the Event");
        about.setContent(event.getDescription());
        about.setDisplayOrder(1);
        about.setVisible(true);
        sectionRepository.save(about);

        EventLandingSection venue = new EventLandingSection();
        venue.setEvent(event);
        venue.setSectionType("VENUE");
        venue.setTitle("Venue & Mode");
        venue.setContent("Mode: " + (event.getEventMode() != null ? event.getEventMode() : "OFFLINE")
                + "\nLocation: " + event.getLocation());
        venue.setDisplayOrder(2);
        venue.setVisible(true);
        sectionRepository.save(venue);

        if (event.getContactEmail() != null || event.getContactPhone() != null) {
            EventLandingSection contact = new EventLandingSection();
            contact.setEvent(event);
            contact.setSectionType("CONTACT");
            contact.setTitle("Contact Information");
            StringBuilder sb = new StringBuilder();
            if (event.getContactEmail() != null) {
                sb.append("Email: ").append(event.getContactEmail()).append("\n");
            }
            if (event.getContactPhone() != null) {
                sb.append("Phone: ").append(event.getContactPhone());
            }
            contact.setContent(sb.toString().trim());
            contact.setDisplayOrder(3);
            contact.setVisible(true);
            sectionRepository.save(contact);
        }
    }

    private void seedDefaultTicketCategory(Event event) {
        if (!ticketCategoryRepository.findByEvent_IdOrderByIdAsc(event.getId()).isEmpty()) {
            return;
        }
        TicketCategory general = new TicketCategory();
        general.setEvent(event);
        general.setName("General");
        general.setDescription("Standard free registration pass");
        general.setQuantity(event.getCapacity());
        general.setActive(true);
        ticketCategoryRepository.save(general);
    }

    public String generateSlug(String title, Long id) {
        String base = title.toLowerCase()
                .trim()
                .replaceAll("[^a-z0-9]+", "-")
                .replaceAll("^-|-$", "");
        if (base.isEmpty()) {
            base = "event";
        }
        return base + "-" + id;
    }

    @Transactional(readOnly = true)
    public List<Event> getPendingEvents() {
        return eventRepository.findByStatusOrderByEventDateAsc(EventStatus.PENDING);
    }

    @Transactional
    public void approveEvent(Long eventId) {
        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new IllegalArgumentException("Event not found"));
        if (event.getStatus() != EventStatus.PENDING) {
            throw new IllegalArgumentException("Only pending events can be approved.");
        }
        event.setStatus(EventStatus.APPROVED);
        eventRepository.save(event);
    }

    @Transactional
    public void rejectEvent(Long eventId) {
        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new IllegalArgumentException("Event not found"));
        if (event.getStatus() != EventStatus.PENDING) {
            throw new IllegalArgumentException("Only pending events can be rejected.");
        }
        event.setStatus(EventStatus.REJECTED);
        eventRepository.save(event);
    }

    @Transactional(readOnly = true)
    public List<Event> searchEvents(
            String keyword,
            String category,
            String location,
            String sortBy) {

        keyword = cleanValue(keyword);
        category = cleanValue(category);
        location = cleanValue(location);

        Sort sort = Sort.by(Sort.Direction.ASC, "eventDate");
        if ("latest".equalsIgnoreCase(sortBy)) {
            sort = Sort.by(Sort.Direction.DESC, "eventDate");
        }

        return eventRepository.searchApprovedEvents(
                EventStatus.APPROVED, keyword, category, location, sort);
    }

    @Transactional(readOnly = true)
    public List<String> getEventCategories() {
        return eventRepository.findDistinctCategoriesByStatus(EventStatus.APPROVED);
    }

    private String cleanValue(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        return value.trim();
    }

    @Transactional
    public void updateLandingPage(
            Long eventId,
            EventLandingPageRequest request,
            Long organizerId) {

        Event event = getOrganizerLandingPage(eventId, organizerId);

        if (cleanValue(request.getBannerImageUrl()) != null) {
            event.setBannerImageUrl(request.getBannerImageUrl().trim());
        }
        if (cleanValue(request.getEventLogoUrl()) != null) {
            event.setEventLogoUrl(request.getEventLogoUrl().trim());
        }
        event.setShortDescription(request.getShortDescription());
        event.setOrganizerInformation(request.getOrganizerInformation());
        if (cleanValue(request.getLandingTemplate()) != null) {
            event.setLandingTemplate(request.getLandingTemplate().trim().toUpperCase());
        }
        if (cleanValue(request.getPrimaryColor()) != null) {
            event.setPrimaryColor(request.getPrimaryColor().trim());
        }
        if (cleanValue(request.getAccentColor()) != null) {
            event.setAccentColor(request.getAccentColor().trim());
        }
        if (cleanValue(request.getFontFamily()) != null) {
            event.setFontFamily(request.getFontFamily().trim());
        }
        event.setHeroHeading(cleanValue(request.getHeroHeading()));
        event.setHighlights(cleanValue(request.getHighlights()));

        if (request.isLandingPagePublished()) {
            if (event.getStatus() != EventStatus.APPROVED) {
                throw new IllegalArgumentException("Only approved events can be published.");
            }
            if (event.getSlug() == null || event.getSlug().isBlank()) {
                event.setSlug(generateSlug(event.getTitle(), event.getId()));
            }
            event.setLandingPagePublished(true);
        } else {
            event.setLandingPagePublished(false);
        }

        eventRepository.save(event);
    }

    @Transactional(readOnly = true)
    public Event getPublishedLandingPage(Long eventId) {
        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new IllegalArgumentException("Event not found"));
        if (event.getStatus() != EventStatus.APPROVED) {
            throw new IllegalArgumentException("This event is not available");
        }
        if (!event.isLandingPagePublished()) {
            throw new IllegalArgumentException("This event landing page is not published");
        }
        return event;
    }

    @Transactional(readOnly = true)
    public Event getOrganizerLandingPage(Long eventId, Long organizerId) {
        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new IllegalArgumentException("Event not found"));
        if (!event.getOrganizer().getId().equals(organizerId)) {
            throw new IllegalArgumentException("You cannot access this event");
        }
        return event;
    }

    @Transactional(readOnly = true)
    public Event getPublishedLandingPageBySlug(String slug) {
        return eventRepository
                .findBySlugAndStatusAndLandingPagePublishedTrue(slug, EventStatus.APPROVED)
                .orElseThrow(() -> new IllegalArgumentException("Published event page not found."));
    }
}
