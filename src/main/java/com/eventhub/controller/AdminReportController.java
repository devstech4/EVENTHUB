package com.eventhub.controller;

import java.security.Principal;

import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.eventhub.service.AdminActivityLogService;
import com.eventhub.service.AdminReportService;
import com.eventhub.service.AdminReportService.ReportPayload;
import com.eventhub.service.DashboardStatisticsService;

@Controller
@RequestMapping("/admin/reports")
public class AdminReportController {

    private final AdminReportService reportService;
    private final DashboardStatisticsService statisticsService;
    private final AdminActivityLogService activityLogService;

    public AdminReportController(
            AdminReportService reportService,
            DashboardStatisticsService statisticsService,
            AdminActivityLogService activityLogService) {
        this.reportService = reportService;
        this.statisticsService = statisticsService;
        this.activityLogService = activityLogService;
    }

    @GetMapping
    public String showReportsPage(Model model) {
        model.addAttribute("statistics", statisticsService.getAllStatistics());
        return "admin/reports";
    }

    @GetMapping("/download")
    public ResponseEntity<byte[]> downloadReport(
            @RequestParam String type,
            @RequestParam String format,
            Principal principal) {

        ReportPayload payload = reportService.buildReport(type);
        String adminEmail = principal != null ? principal.getName() : "admin";

        if ("pdf".equalsIgnoreCase(format)) {
            byte[] pdf = reportService.exportPdf(payload);
            activityLogService.log(
                    adminEmail,
                    "REPORT_GENERATED",
                    "REPORT",
                    null,
                    "Downloaded PDF report for: " + type + " (" + payload.rows().size() + " rows)");
            return ResponseEntity.ok()
                    .header(HttpHeaders.CONTENT_DISPOSITION,
                            "attachment; filename=\"eventhub-" + type + "-report.pdf\"")
                    .contentType(MediaType.APPLICATION_PDF)
                    .body(pdf);
        }

        byte[] excel = reportService.exportExcel(payload);
        activityLogService.log(
                adminEmail,
                "REPORT_GENERATED",
                "REPORT",
                null,
                "Downloaded Excel report for: " + type + " (" + payload.rows().size() + " rows)");
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION,
                        "attachment; filename=\"eventhub-" + type + "-report.xls\"")
                .contentType(MediaType.parseMediaType("application/vnd.ms-excel"))
                .body(excel);
    }
}
