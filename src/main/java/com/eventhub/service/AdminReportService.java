package com.eventhub.service;

import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.eventhub.entity.Event;
import com.eventhub.entity.EventRegistration;
import com.eventhub.entity.Organization;
import com.eventhub.entity.Role;
import com.eventhub.entity.User;
import com.eventhub.repository.EventRegistrationRepository;
import com.eventhub.repository.EventRepository;
import com.eventhub.repository.OrganizationRepository;
import com.eventhub.repository.UserRepository;

/**
 * Builds platform reports and renders downloadable PDF 1.4 and Excel SpreadsheetML (.xls) files
 * without external document-library dependencies.
 */
@Service
public class AdminReportService {

    private static final DateTimeFormatter DATE_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private final UserRepository userRepository;
    private final OrganizationRepository organizationRepository;
    private final EventRepository eventRepository;
    private final EventRegistrationRepository registrationRepository;

    public AdminReportService(
            UserRepository userRepository,
            OrganizationRepository organizationRepository,
            EventRepository eventRepository,
            EventRegistrationRepository registrationRepository) {

        this.userRepository = userRepository;
        this.organizationRepository = organizationRepository;
        this.eventRepository = eventRepository;
        this.registrationRepository = registrationRepository;
    }

    public record ReportPayload(String title, List<String> headers, List<List<String>> rows) {}

    @Transactional(readOnly = true)
    public ReportPayload buildReport(String type) {
        return switch (type.toLowerCase()) {
            case "users" -> buildUsersReport();
            case "organizers" -> buildOrganizersReport();
            case "attendees" -> buildAttendeesReport();
            case "events" -> buildEventsReport();
            case "registrations" -> buildRegistrationsReport();
            default -> throw new IllegalArgumentException("Unknown report type: " + type);
        };
    }

    private ReportPayload buildUsersReport() {
        List<String> headers = List.of("ID", "Full Name", "Email", "Role", "Status", "Created At");
        List<List<String>> rows = new ArrayList<>();
        for (User u : userRepository.findAll()) {
            rows.add(List.of(
                    String.valueOf(u.getId()),
                    safe(u.getFullName()),
                    safe(u.getEmail()),
                    u.getRole() != null ? u.getRole().name() : "",
                    u.isEnabled() ? "Active" : "Inactive",
                    u.getCreatedAt() != null ? u.getCreatedAt().format(DATE_FMT) : ""));
        }
        return new ReportPayload("EventHub - All Users Report", headers, rows);
    }

    private ReportPayload buildOrganizersReport() {
        List<String> headers = List.of("User ID", "Organization", "Contact Name", "Email", "Phone", "Status");
        List<List<String>> rows = new ArrayList<>();
        for (User u : userRepository.findByRoleOrderByCreatedAtDesc(Role.ORGANIZER)) {
            Organization org = organizationRepository.findByUser_Id(u.getId()).orElse(null);
            rows.add(List.of(
                    String.valueOf(u.getId()),
                    org != null ? safe(org.getOrganizationName()) : "-",
                    safe(u.getFullName()),
                    safe(u.getEmail()),
                    org != null ? safe(org.getPhone()) : "-",
                    u.isEnabled() ? "Active" : "Inactive"));
        }
        return new ReportPayload("EventHub - Organizers Report", headers, rows);
    }

    private ReportPayload buildAttendeesReport() {
        List<String> headers = List.of("User ID", "Full Name", "Email", "Status", "Joined At");
        List<List<String>> rows = new ArrayList<>();
        for (User u : userRepository.findByRoleOrderByCreatedAtDesc(Role.ATTENDEE)) {
            rows.add(List.of(
                    String.valueOf(u.getId()),
                    safe(u.getFullName()),
                    safe(u.getEmail()),
                    u.isEnabled() ? "Active" : "Inactive",
                    u.getCreatedAt() != null ? u.getCreatedAt().format(DATE_FMT) : ""));
        }
        return new ReportPayload("EventHub - Attendees Report", headers, rows);
    }

    private ReportPayload buildEventsReport() {
        List<String> headers = List.of("ID", "Title", "Category", "Mode", "Location", "Capacity", "Status");
        List<List<String>> rows = new ArrayList<>();
        for (Event e : eventRepository.findAllByOrderByEventDateAsc()) {
            rows.add(List.of(
                    String.valueOf(e.getId()),
                    safe(e.getTitle()),
                    safe(e.getCategory()),
                    safe(e.getEventMode()),
                    safe(e.getLocation()),
                    String.valueOf(e.getCapacity()),
                    e.getStatus() != null ? e.getStatus().name() : ""));
        }
        return new ReportPayload("EventHub - Events Report", headers, rows);
    }

    private ReportPayload buildRegistrationsReport() {
        List<String> headers = List.of("Reg ID", "Code", "Event", "Participant", "Email", "Ticket", "Status", "Date");
        List<List<String>> rows = new ArrayList<>();
        for (EventRegistration r : registrationRepository.findAll()) {
            String name = r.getAttendee() != null ? r.getAttendee().getFullName() : r.getAttendeeName();
            String email = r.getAttendee() != null ? r.getAttendee().getEmail() : r.getAttendeeEmail();
            String ticket = r.getTicketCategory() != null ? r.getTicketCategory().getName() : "General";
            rows.add(List.of(
                    String.valueOf(r.getId()),
                    safe(r.getRegistrationCode()),
                    r.getEvent() != null ? safe(r.getEvent().getTitle()) : "-",
                    safe(name),
                    safe(email),
                    ticket,
                    r.getStatus() != null ? r.getStatus().name() : "",
                    r.getRegisteredAt() != null ? r.getRegisteredAt().format(DATE_FMT) : ""));
        }
        return new ReportPayload("EventHub - Registrations Report", headers, rows);
    }

    /**
     * Generates an Excel SpreadsheetML (.xls) XML workbook compatible with Microsoft Excel.
     */
    public byte[] exportExcel(ReportPayload payload) {
        StringBuilder xml = new StringBuilder();
        xml.append("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n")
           .append("<?mso-application progid=\"Excel.Sheet\"?>\n")
           .append("<Workbook xmlns=\"urn:schemas-microsoft-com:office:spreadsheet\"\n")
           .append(" xmlns:ss=\"urn:schemas-microsoft-com:office:spreadsheet\">\n")
           .append("<Styles>\n")
           .append("  <Style ss:ID=\"Header\"><Font ss:Bold=\"1\" ss:Color=\"#FFFFFF\"/>")
           .append("<Interior ss:Color=\"#172554\" ss:Pattern=\"Solid\"/></Style>\n")
           .append("  <Style ss:ID=\"Title\"><Font ss:Bold=\"1\" ss:Size=\"13\"/></Style>\n")
           .append("</Styles>\n")
           .append("<Worksheet ss:Name=\"Report\">\n<Table>\n");

        xml.append("<Row><Cell ss:StyleID=\"Title\"><Data ss:Type=\"String\">")
           .append(escapeXml(payload.title()))
           .append("</Data></Cell></Row>\n");

        xml.append("<Row><Cell><Data ss:Type=\"String\">Generated: ")
           .append(LocalDateTime.now().format(DATE_FMT))
           .append("</Data></Cell></Row>\n");

        xml.append("<Row>");
        for (String h : payload.headers()) {
            xml.append("<Cell ss:StyleID=\"Header\"><Data ss:Type=\"String\">")
               .append(escapeXml(h))
               .append("</Data></Cell>");
        }
        xml.append("</Row>\n");

        for (List<String> row : payload.rows()) {
            xml.append("<Row>");
            for (String cell : row) {
                xml.append("<Cell><Data ss:Type=\"String\">")
                   .append(escapeXml(cell))
                   .append("</Data></Cell>");
            }
            xml.append("</Row>\n");
        }

        xml.append("</Table>\n</Worksheet>\n</Workbook>");
        return xml.toString().getBytes(StandardCharsets.UTF_8);
    }

    /**
     * Generates a valid multi-page PDF 1.4 document with tabular rows using pure Java.
     */
    public byte[] exportPdf(ReportPayload payload) {
        List<String> lines = new ArrayList<>();
        lines.add(payload.title());
        lines.add("Generated: " + LocalDateTime.now().format(DATE_FMT)
                + " | Total Records: " + payload.rows().size());
        lines.add("------------------------------------------------------------------------------------");
        lines.add(formatRow(payload.headers()));
        lines.add("------------------------------------------------------------------------------------");
        for (List<String> row : payload.rows()) {
            lines.add(formatRow(row));
        }
        if (payload.rows().isEmpty()) {
            lines.add("(No records found)");
        }

        int linesPerPage = 44;
        List<List<String>> pages = new ArrayList<>();
        for (int i = 0; i < lines.size(); i += linesPerPage) {
            pages.add(lines.subList(i, Math.min(i + linesPerPage, lines.size())));
        }

        // Object numbering:
        // 1: Catalog, 2: Pages, 3: Font (Courier for aligned columns),
        // then pairs of (Page obj, Content stream obj)
        int numPages = pages.size();
        List<String> objects = new ArrayList<>();
        StringBuilder kids = new StringBuilder();
        for (int p = 0; p < numPages; p++) {
            int pageObjId = 4 + p * 2;
            kids.append(pageObjId).append(" 0 R ");
        }

        objects.add("1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n");
        objects.add("2 0 obj\n<< /Type /Pages /Kids [" + kids.toString().trim()
                + "] /Count " + numPages + " >>\nendobj\n");
        objects.add("3 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Courier >>\nendobj\n");

        for (int p = 0; p < numPages; p++) {
            int pageObjId = 4 + p * 2;
            int contentObjId = 5 + p * 2;

            StringBuilder stream = new StringBuilder();
            stream.append("BT\n/F1 9 Tf\n40 760 Td\n14 TL\n");
            for (String line : pages.get(p)) {
                stream.append("(").append(escapePdf(line)).append(") Tj\nT*\n");
            }
            stream.append("ET\n");
            String streamStr = stream.toString();

            objects.add(pageObjId + " 0 obj\n<< /Type /Page /Parent 2 0 R "
                    + "/MediaBox [0 0 612 792] /Resources << /Font << /F1 3 0 R >> >> "
                    + "/Contents " + contentObjId + " 0 R >>\nendobj\n");
            objects.add(contentObjId + " 0 obj\n<< /Length "
                    + streamStr.getBytes(StandardCharsets.ISO_8859_1).length
                    + " >>\nstream\n" + streamStr + "endstream\nendobj\n");
        }

        ByteArrayOutputStream out = new ByteArrayOutputStream();
        writeAscii(out, "%PDF-1.4\n");
        List<Integer> offsets = new ArrayList<>();
        for (String obj : objects) {
            offsets.add(out.size());
            writeAscii(out, obj);
        }

        int xrefOffset = out.size();
        writeAscii(out, "xref\n0 " + (objects.size() + 1) + "\n");
        writeAscii(out, "0000000000 65535 f \n");
        for (int off : offsets) {
            writeAscii(out, String.format("%010d 00000 n \n", off));
        }
        writeAscii(out, "trailer\n<< /Size " + (objects.size() + 1)
                + " /Root 1 0 R >>\nstartxref\n" + xrefOffset + "\n%%EOF");
        return out.toByteArray();
    }

    private void writeAscii(ByteArrayOutputStream out, String text) {
        byte[] bytes = text.getBytes(StandardCharsets.ISO_8859_1);
        out.write(bytes, 0, bytes.length);
    }

    private String formatRow(List<String> cols) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < cols.size(); i++) {
            String v = cols.get(i);
            if (v.length() > 18) {
                v = v.substring(0, 16) + "..";
            }
            sb.append(v);
            if (i < cols.size() - 1) {
                sb.append(" | ");
            }
        }
        String row = sb.toString();
        return row.length() > 96 ? row.substring(0, 96) : row;
    }

    private String escapePdf(String text) {
        String ascii = text.replaceAll("[^\\x20-\\x7E]", "?");
        return ascii.replace("\\", "\\\\")
                    .replace("(", "\\(")
                    .replace(")", "\\)");
    }

    private String escapeXml(String text) {
        if (text == null) {
            return "";
        }
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&apos;");
    }

    private String safe(String value) {
        return value != null ? value : "";
    }
}
