
package com.eventhub.service;

import java.util.LinkedHashMap;
import java.util.Map;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.eventhub.entity.EventStatus;
import com.eventhub.entity.RegistrationStatus;
import com.eventhub.repository.EventRepository;
import com.eventhub.repository.EventRegistrationRepository;

@Service
@Transactional(readOnly = true)
public class OrganizerStatisticsService {

    private final EventRepository eventRepository;
    private final EventRegistrationRepository registrationRepository;

    public OrganizerStatisticsService(
            EventRepository eventRepository,
            EventRegistrationRepository registrationRepository) {

        this.eventRepository = eventRepository;
        this.registrationRepository = registrationRepository;
    }

    public Map<String, Long> getStatistics(Long organizerId) {

        Map<String, Long> statistics = new LinkedHashMap<>();

        // Event statistics
        statistics.put(
                "totalEvents",
                eventRepository.countByOrganizer_Id(organizerId)
        );

        statistics.put(
                "activeEvents",
                eventRepository.countByOrganizer_IdAndLandingPagePublishedTrue(
                        organizerId
                )
        );

        statistics.put(
                "approvedEvents",
                eventRepository.countByOrganizer_IdAndStatus(
                        organizerId,
                        EventStatus.APPROVED
                )
        );

        statistics.put(
                "pendingEvents",
                eventRepository.countByOrganizer_IdAndStatus(
                        organizerId,
                        EventStatus.PENDING
                )
        );

        statistics.put(
                "rejectedEvents",
                eventRepository.countByOrganizer_IdAndStatus(
                        organizerId,
                        EventStatus.REJECTED
                )
        );

        // Registration statistics
        statistics.put(
                "totalRegistrations",
                registrationRepository.countByEvent_Organizer_Id(
                        organizerId
                )
        );

        statistics.put(
                "activeRegistrations",
                registrationRepository.countByEvent_Organizer_IdAndStatus(
                        organizerId,
                        RegistrationStatus.REGISTERED
                )
        );

        statistics.put(
                "cancelledRegistrations",
                registrationRepository.countByEvent_Organizer_IdAndStatus(
                        organizerId,
                        RegistrationStatus.CANCELLED
                )
        );

        return statistics;
    }
}
