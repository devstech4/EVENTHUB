package com.eventhub.service;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.eventhub.entity.AdminActivityLog;
import com.eventhub.repository.AdminActivityLogRepository;

@Service
public class AdminActivityLogService {

    private final AdminActivityLogRepository logRepository;

    public AdminActivityLogService(AdminActivityLogRepository logRepository) {
        this.logRepository = logRepository;
    }

    @Transactional
    public void log(
            String adminEmail,
            String actionType,
            String targetType,
            Long targetId,
            String description) {

        AdminActivityLog entry = new AdminActivityLog();
        entry.setAdminEmail(adminEmail != null ? adminEmail : "system");
        entry.setActionType(actionType);
        entry.setTargetType(targetType);
        entry.setTargetId(targetId);
        entry.setDescription(description);
        logRepository.save(entry);
    }

    @Transactional(readOnly = true)
    public List<AdminActivityLog> getRecentLogs() {
        return logRepository.findTop10ByOrderByCreatedAtDesc();
    }

    @Transactional(readOnly = true)
    public List<AdminActivityLog> searchLogs(String keyword, String actionType) {
        String cleanKeyword = (keyword != null && !keyword.isBlank()) ? keyword.trim() : null;
        String cleanAction = (actionType != null && !actionType.isBlank()) ? actionType.trim() : null;
        return logRepository.searchLogs(cleanKeyword, cleanAction);
    }

    @Transactional(readOnly = true)
    public List<String> getActionTypes() {
        return logRepository.findDistinctActionTypes();
    }
}
