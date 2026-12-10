
package com.eventhub.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.eventhub.entity.RegistrationAnswer;

public interface RegistrationAnswerRepository
        extends JpaRepository<RegistrationAnswer, Long> {

    List<RegistrationAnswer> findByRegistration_Id(Long registrationId);

    void deleteByRegistration_Id(Long registrationId);
}
