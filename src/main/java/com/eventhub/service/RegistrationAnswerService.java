
package com.eventhub.service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.eventhub.entity.EventFormField;
import com.eventhub.entity.EventRegistration;
import com.eventhub.entity.FormFieldType;
import com.eventhub.entity.RegistrationAnswer;

import com.eventhub.repository.EventFormFieldRepository;
import com.eventhub.repository.EventRegistrationRepository;
import com.eventhub.repository.RegistrationAnswerRepository;

@Service
public class RegistrationAnswerService {

    private final RegistrationAnswerRepository answerRepository;
    private final EventFormFieldRepository fieldRepository;
    private final EventRegistrationRepository registrationRepository;

    public RegistrationAnswerService(
            RegistrationAnswerRepository answerRepository,
            EventFormFieldRepository fieldRepository,
            EventRegistrationRepository registrationRepository) {

        this.answerRepository = answerRepository;
        this.fieldRepository = fieldRepository;
        this.registrationRepository = registrationRepository;
    }

    // ==========================================
    // SAVE ANSWERS FOR LOGGED-IN ATTENDEE
    // ==========================================

    @Transactional
    public void saveAnswers(
            Long eventId,
            Long registrationId,
            Long attendeeId,
            Map<Long, String> answers) {

        EventRegistration registration = getRegistration(registrationId);

        if (registration.getAttendee() == null
                || !registration.getAttendee().getId().equals(attendeeId)) {

            throw new SecurityException(
                    "You cannot access this registration.");
        }

        validateEvent(registration, eventId);

        saveAnswersInternal(registration, eventId, answers);
    }

    // ==========================================
    // SAVE ANSWERS FOR GUEST REGISTRATION
    // ==========================================

    @Transactional
    public void saveGuestAnswers(
            Long eventId,
            Long registrationId,
            String attendeeEmail,
            Map<Long, String> answers) {

        EventRegistration registration = getRegistration(registrationId);

        if (registration.getAttendee() != null) {
            throw new SecurityException(
                    "This is not a guest registration.");
        }

        if (attendeeEmail == null
                || registration.getAttendeeEmail() == null
                || !registration.getAttendeeEmail()
                        .equalsIgnoreCase(attendeeEmail.trim())) {

            throw new SecurityException(
                    "Registration email does not match.");
        }

        validateEvent(registration, eventId);

        saveAnswersInternal(registration, eventId, answers);
    }

    // ==========================================
    // COMMON ANSWER SAVING METHOD
    // ==========================================

    private void saveAnswersInternal(
            EventRegistration registration,
            Long eventId,
            Map<Long, String> answers) {

        if (answers == null) {
            answers = new HashMap<>();
        }

        List<EventFormField> activeFields =
                fieldRepository
                        .findByEvent_IdAndActiveTrueOrderByDisplayOrderAsc(
                                eventId);

        // Check whether submitted field IDs belong to this event.
        Set<Long> validFieldIds = activeFields.stream()
                .map(EventFormField::getId)
                .collect(Collectors.toSet());

        for (Long fieldId : answers.keySet()) {

            if (fieldId == null || !validFieldIds.contains(fieldId)) {
                throw new IllegalArgumentException(
                        "Invalid registration form field.");
            }
        }

        // Validate all answers before saving.
        for (EventFormField field : activeFields) {

            String answer = answers.get(field.getId());

            if (field.isRequired()
                    && (answer == null || answer.trim().isEmpty())) {

                throw new IllegalArgumentException(
                        field.getLabel() + " is required.");
            }

            if (answer != null && !answer.trim().isEmpty()) {

                if (answer.length() > 3000) {
                    throw new IllegalArgumentException(
                            "Answer is too long for " + field.getLabel());
                }

                validateFieldAnswer(field, answer.trim());
            }
        }

        // Remove previously saved answers.
        answerRepository.deleteByRegistration_Id(registration.getId());

        // Save the new answers.
        for (EventFormField field : activeFields) {

            String answer = answers.get(field.getId());

            if (answer != null && !answer.trim().isEmpty()) {

                RegistrationAnswer registrationAnswer =
                        new RegistrationAnswer();

                registrationAnswer.setRegistration(registration);
                registrationAnswer.setFormField(field);
                registrationAnswer.setAnswer(answer.trim());

                answerRepository.save(registrationAnswer);
            }
        }
    }

    // ==========================================
    // VALIDATE EVENT OWNERSHIP
    // ==========================================

    private void validateEvent(
            EventRegistration registration,
            Long eventId) {

        if (registration.getEvent() == null
                || !registration.getEvent().getId().equals(eventId)) {

            throw new IllegalArgumentException(
                    "Registration does not belong to this event.");
        }
    }

    // ==========================================
    // GET REGISTRATION
    // ==========================================

    private EventRegistration getRegistration(Long registrationId) {

        return registrationRepository.findById(registrationId)
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Registration not found."));
    }

    // ==========================================
    // VALIDATE DYNAMIC FIELD ANSWERS
    // ==========================================

    private void validateFieldAnswer(
            EventFormField field,
            String answer) {

        FormFieldType type = field.getFieldType();

        if (type == null) {
            throw new IllegalArgumentException(
                    "Invalid field type.");
        }

        switch (type) {

            case DROPDOWN:
            case RADIO:
            case CHECKBOX:

                validateOptions(field, answer);
                break;

            case EMAIL:

                if (!answer.matches(
                        "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$")) {

                    throw new IllegalArgumentException(
                            "Please enter a valid email address for "
                                    + field.getLabel());
                }

                break;

            case NUMBER:

                try {
                    new BigDecimal(answer);
                } catch (NumberFormatException e) {

                    throw new IllegalArgumentException(
                            "Please enter a valid number for "
                                    + field.getLabel());
                }

                break;

            case PHONE:

                if (!answer.matches("^[+0-9()\\-\\s]{7,20}$")) {

                    throw new IllegalArgumentException(
                            "Please enter a valid phone number for "
                                    + field.getLabel());
                }

                break;

            case DATE:

                try {
                    LocalDate.parse(answer);
                } catch (DateTimeParseException e) {

                    throw new IllegalArgumentException(
                            "Please enter a valid date for "
                                    + field.getLabel());
                }

                break;

            case TEXT:
            case TEXTAREA:
                break;

            default:
                throw new IllegalArgumentException(
                        "Unsupported registration field type.");
        }
    }

    // ==========================================
    // VALIDATE DROPDOWN, RADIO AND CHECKBOX
    // ==========================================

    private void validateOptions(
            EventFormField field,
            String answer) {

        if (field.getOptions() == null
                || field.getOptions().trim().isEmpty()) {

            throw new IllegalArgumentException(
                    "Options are missing for " + field.getLabel());
        }

        Set<String> allowedOptions = new HashSet<>();

        Arrays.stream(field.getOptions().split(","))
                .map(String::trim)
                .filter(option -> !option.isEmpty())
                .forEach(allowedOptions::add);

        if (allowedOptions.isEmpty()) {
            throw new IllegalArgumentException(
                    "No valid options available for "
                            + field.getLabel());
        }

        String[] selectedOptions;

        if (field.getFieldType() == FormFieldType.CHECKBOX) {
            selectedOptions = answer.split(",");
        } else {
            selectedOptions = new String[] { answer };
        }

        for (String selected : selectedOptions) {

            String value = selected.trim();

            if (value.isEmpty()
                    || !allowedOptions.contains(value)) {

                throw new IllegalArgumentException(
                        "Invalid option selected for "
                                + field.getLabel());
            }
        }

        if (field.getFieldType() != FormFieldType.CHECKBOX
                && selectedOptions.length > 1) {

            throw new IllegalArgumentException(
                    "Only one option can be selected for "
                            + field.getLabel());
        }
    }

    // ==========================================
    // GET ANSWERS FOR A REGISTRATION
    // ==========================================

    @Transactional(readOnly = true)
    public List<RegistrationAnswer> getRegistrationAnswers(
            Long registrationId) {

        return answerRepository.findByRegistration_Id(registrationId);
    }
}
