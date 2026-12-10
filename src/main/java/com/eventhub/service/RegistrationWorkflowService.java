package com.eventhub.service;

import java.util.Map;

import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.eventhub.dto.GuestRegistrationEmailEvent;
import com.eventhub.dto.GuestRegistrationResult;
import com.eventhub.entity.Event;
import com.eventhub.entity.User;
import com.eventhub.repository.EventRepository;

@Service
public class RegistrationWorkflowService {

    private final EventRegistrationService registrationService;
    private final RegistrationAnswerService answerService;
    private final EventRepository eventRepository;
    private final ApplicationEventPublisher eventPublisher;

    public RegistrationWorkflowService(
            EventRegistrationService registrationService,
            RegistrationAnswerService answerService,
            EventRepository eventRepository,
            ApplicationEventPublisher eventPublisher) {

        this.registrationService = registrationService;
        this.answerService = answerService;
        this.eventRepository = eventRepository;
        this.eventPublisher = eventPublisher;
    }

    @Transactional
    public Long registerWithAnswers(
            Long eventId,
            User attendee,
            Map<Long, String> answers) {
        return registerWithAnswers(eventId, attendee, null, null, answers);
    }

    @Transactional
    public Long registerWithAnswers(
            Long eventId,
            User attendee,
            Long ticketCategoryId,
            String attendeePhone,
            Map<Long, String> answers) {

        Long registrationId = registrationService.registerForEvent(
                eventId, attendee, ticketCategoryId, attendeePhone);

        answerService.saveAnswers(eventId, registrationId, attendee.getId(), answers);

        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new IllegalArgumentException("Event not found."));

        eventPublisher.publishEvent(new GuestRegistrationEmailEvent(
                attendee.getFullName(),
                attendee.getEmail(),
                event.getTitle(),
                event.getLocation(),
                registrationId,
                null
        ));

        return registrationId;
    }

    @Transactional
    public GuestRegistrationResult registerGuestWithAnswers(
            Long eventId,
            String attendeeName,
            String attendeeEmail,
            Map<Long, String> answers) {
        return registerGuestWithAnswers(
                eventId, attendeeName, attendeeEmail, null, null, answers);
    }

    @Transactional
    public GuestRegistrationResult registerGuestWithAnswers(
            Long eventId,
            String attendeeName,
            String attendeeEmail,
            String attendeePhone,
            Long ticketCategoryId,
            Map<Long, String> answers) {

        GuestRegistrationResult result = registrationService.registerGuestForEvent(
                eventId, attendeeName, attendeeEmail, attendeePhone, ticketCategoryId);

        answerService.saveGuestAnswers(
                eventId, result.getRegistrationId(), attendeeEmail, answers);

        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new IllegalArgumentException("Event not found."));

        GuestRegistrationEmailEvent emailEvent = new GuestRegistrationEmailEvent(
                attendeeName,
                attendeeEmail,
                event.getTitle(),
                event.getLocation(),
                result.getRegistrationId(),
                result.getCancellationToken()
        );

        eventPublisher.publishEvent(emailEvent);
        return result;
    }
}
