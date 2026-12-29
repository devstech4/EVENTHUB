package com.eventhub.service;

import java.util.LinkedHashMap;
import java.util.Map;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.eventhub.entity.EventStatus;
import com.eventhub.entity.RegistrationStatus;
import com.eventhub.entity.Role;
import com.eventhub.repository.EventRegistrationRepository;
import com.eventhub.repository.EventRepository;
import com.eventhub.repository.UserRepository;

@Service
@Transactional(readOnly = true)
public class DashboardStatisticsService {

    private final EventRepository eventRepository;
    private final EventRegistrationRepository registrationRepository;
    private final UserRepository userRepository;

    public DashboardStatisticsService(
            EventRepository eventRepository,
            EventRegistrationRepository registrationRepository,
            UserRepository userRepository) {

        this.eventRepository = eventRepository;
        this.registrationRepository = registrationRepository;
        this.userRepository = userRepository;
    }

    public Map<String, Long> getUserStatistics() {
        Map<String, Long> statistics = new LinkedHashMap<>();
        statistics.put("totalUsers", userRepository.count());
        statistics.put("totalOrganizers", userRepository.countByRole(Role.ORGANIZER));
        statistics.put("totalAttendees", userRepository.countByRole(Role.ATTENDEE));
        return statistics;
    }

    public Map<String, Long> getEventStatistics() {
        Map<String, Long> statistics = new LinkedHashMap<>();
        statistics.put("totalEvents", eventRepository.count());
        statistics.put("approvedEvents", eventRepository.countByStatus(EventStatus.APPROVED));
        statistics.put("pendingEvents", eventRepository.countByStatus(EventStatus.PENDING));
        statistics.put("rejectedEvents", eventRepository.countByStatus(EventStatus.REJECTED));
        return statistics;
    }

    public Map<String, Long> getRegistrationStatistics() {
        Map<String, Long> statistics = new LinkedHashMap<>();
        statistics.put("totalRegistrations", registrationRepository.count());
        statistics.put("activeRegistrations",
                registrationRepository.countByStatus(RegistrationStatus.REGISTERED));
        statistics.put("cancelledRegistrations",
                registrationRepository.countByStatus(RegistrationStatus.CANCELLED));
        return statistics;
    }

    public Map<String, Long> getAllStatistics() {
        Map<String, Long> statistics = new LinkedHashMap<>();
        statistics.putAll(getUserStatistics());
        statistics.putAll(getEventStatistics());
        statistics.putAll(getRegistrationStatistics());
        return statistics;
    }
}
