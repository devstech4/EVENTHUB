
package com.eventhub.repository;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import com.eventhub.entity.Organization;

@Repository
public interface OrganizationRepository
        extends JpaRepository<Organization, Long> {

    Optional<Organization> findByUser_Id(Long userId);
}
