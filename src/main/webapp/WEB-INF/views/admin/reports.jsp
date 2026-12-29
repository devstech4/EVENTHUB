<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reports Management - EventHub Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
</head>
<body>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/WEB-INF/views/admin/admin-sidebar.jsp">
            <jsp:param name="active" value="reports"/>
        </jsp:include>

        <div class="col-lg-10 p-4">
            <h2 class="fw-bold mb-1">Reports Management</h2>
            <p class="text-muted mb-4">Generate and download platform reports in PDF or Excel format. All downloads are logged in Activity Logs.</p>

            <div class="row g-4">
                <div class="col-md-6 col-xl-4">
                    <div class="admin-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <h5 class="fw-bold mb-0">Users Report</h5>
                            <span class="badge bg-primary">${statistics.totalUsers} records</span>
                        </div>
                        <p class="text-muted small">All registered users across roles, statuses, and join dates.</p>
                        <div class="d-flex gap-2">
                            <a href="${pageContext.request.contextPath}/admin/reports/download?type=users&format=pdf" class="btn btn-danger btn-sm flex-fill">
                                <i class="bi bi-file-pdf me-1"></i> Download PDF
                            </a>
                            <a href="${pageContext.request.contextPath}/admin/reports/download?type=users&format=excel" class="btn btn-success btn-sm flex-fill">
                                <i class="bi bi-file-earmark-excel me-1"></i> Download Excel
                            </a>
                        </div>
                    </div>
                </div>

                <div class="col-md-6 col-xl-4">
                    <div class="admin-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <h5 class="fw-bold mb-0">Organizers Report</h5>
                            <span class="badge bg-primary">${statistics.totalOrganizers} records</span>
                        </div>
                        <p class="text-muted small">Organization names, contact people, emails, phone numbers, and status.</p>
                        <div class="d-flex gap-2">
                            <a href="${pageContext.request.contextPath}/admin/reports/download?type=organizers&format=pdf" class="btn btn-danger btn-sm flex-fill">
                                <i class="bi bi-file-pdf me-1"></i> Download PDF
                            </a>
                            <a href="${pageContext.request.contextPath}/admin/reports/download?type=organizers&format=excel" class="btn btn-success btn-sm flex-fill">
                                <i class="bi bi-file-earmark-excel me-1"></i> Download Excel
                            </a>
                        </div>
                    </div>
                </div>

                <div class="col-md-6 col-xl-4">
                    <div class="admin-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <h5 class="fw-bold mb-0">Attendees Report</h5>
                            <span class="badge bg-primary">${statistics.totalAttendees} records</span>
                        </div>
                        <p class="text-muted small">Registered attendee accounts, verification status, and join timestamps.</p>
                        <div class="d-flex gap-2">
                            <a href="${pageContext.request.contextPath}/admin/reports/download?type=attendees&format=pdf" class="btn btn-danger btn-sm flex-fill">
                                <i class="bi bi-file-pdf me-1"></i> Download PDF
                            </a>
                            <a href="${pageContext.request.contextPath}/admin/reports/download?type=attendees&format=excel" class="btn btn-success btn-sm flex-fill">
                                <i class="bi bi-file-earmark-excel me-1"></i> Download Excel
                            </a>
                        </div>
                    </div>
                </div>

                <div class="col-md-6 col-xl-4">
                    <div class="admin-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <h5 class="fw-bold mb-0">Events Report</h5>
                            <span class="badge bg-primary">${statistics.totalEvents} records</span>
                        </div>
                        <p class="text-muted small">Event titles, categories, modes, venues, capacity, and approval status.</p>
                        <div class="d-flex gap-2">
                            <a href="${pageContext.request.contextPath}/admin/reports/download?type=events&format=pdf" class="btn btn-danger btn-sm flex-fill">
                                <i class="bi bi-file-pdf me-1"></i> Download PDF
                            </a>
                            <a href="${pageContext.request.contextPath}/admin/reports/download?type=events&format=excel" class="btn btn-success btn-sm flex-fill">
                                <i class="bi bi-file-earmark-excel me-1"></i> Download Excel
                            </a>
                        </div>
                    </div>
                </div>

                <div class="col-md-6 col-xl-4">
                    <div class="admin-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <h5 class="fw-bold mb-0">Registrations Report</h5>
                            <span class="badge bg-primary">${statistics.totalRegistrations} records</span>
                        </div>
                        <p class="text-muted small">Booking codes, events, participant details, ticket tiers, and statuses.</p>
                        <div class="d-flex gap-2">
                            <a href="${pageContext.request.contextPath}/admin/reports/download?type=registrations&format=pdf" class="btn btn-danger btn-sm flex-fill">
                                <i class="bi bi-file-pdf me-1"></i> Download PDF
                            </a>
                            <a href="${pageContext.request.contextPath}/admin/reports/download?type=registrations&format=excel" class="btn btn-success btn-sm flex-fill">
                                <i class="bi bi-file-earmark-excel me-1"></i> Download Excel
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

</body>
</html>
