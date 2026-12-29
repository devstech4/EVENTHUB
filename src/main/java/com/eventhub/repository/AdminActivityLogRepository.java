package com.eventhub.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.eventhub.entity.AdminActivityLog;

public interface AdminActivityLogRepository extends JpaRepository<AdminActivityLog, Long> {

    List<AdminActivityLog> findTop10ByOrderByCreatedAtDesc();

    @Query("""
        SELECT l FROM AdminActivityLog l
        WHERE (:actionType IS NULL OR l.actionType = :actionType)
        AND (
            :keyword IS NULL
            OR LOWER(l.description) LIKE LOWER(CONCAT('%', :keyword, '%'))
            OR LOWER(l.adminEmail) LIKE LOWER(CONCAT('%', :keyword, '%'))
            OR LOWER(l.targetType) LIKE LOWER(CONCAT('%', :keyword, '%'))
        )
        ORDER BY l.createdAt DESC
        """)
    List<AdminActivityLog> searchLogs(
            @Param("keyword") String keyword,
            @Param("actionType") String actionType);

    @Query("SELECT DISTINCT l.actionType FROM AdminActivityLog l ORDER BY l.actionType")
    List<String> findDistinctActionTypes();
}
