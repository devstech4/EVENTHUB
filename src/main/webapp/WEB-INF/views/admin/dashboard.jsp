<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard | EventHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/WEB-INF/views/admin/admin-sidebar.jsp">
            <jsp:param name="active" value="dashboard"/>
        </jsp:include>

        <div class="col-lg-10 p-4">
            <div class="d-flex flex-wrap justify-content-between align-items-center mb-4">
                <div>
                    <h2 class="fw-bold mb-1">Platform Overview</h2>
                    <p class="text-muted mb-0">Live metrics across users, organizers, attendees, events, and registrations.</p>
                </div>
                <div class="d-flex gap-2">
                    <a href="${pageContext.request.contextPath}/admin/reports" class="btn btn-outline-primary">
                        <i class="bi bi-download me-1"></i> Export Reports
                    </a>
                    <a href="${pageContext.request.contextPath}/admin/pending-events" class="btn btn-warning">
                        <i class="bi bi-clock-history me-1"></i> Review Pending (${statistics.pendingEvents})
                    </a>
                </div>
            </div>

            <!-- 8 Numerical Statistics Cards -->
            <div class="row g-3 mb-4">
                <div class="col-sm-6 col-xl-3">
                    <div class="admin-card p-3">
                        <div class="d-flex justify-content-between align-items-center">
                            <span class="text-muted small fw-semibold">Total Users</span>
                            <i class="bi bi-people fs-4 text-primary"></i>
                        </div>
                        <h2 class="fw-bold mt-2 mb-0"><c:out value="${statistics.totalUsers}"/></h2>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="admin-card p-3">
                        <div class="d-flex justify-content-between align-items-center">
                            <span class="text-muted small fw-semibold">Total Organizers</span>
                            <i class="bi bi-building fs-4 text-indigo text-primary"></i>
                        </div>
                        <h2 class="fw-bold mt-2 mb-0"><c:out value="${statistics.totalOrganizers}"/></h2>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="admin-card p-3">
                        <div class="d-flex justify-content-between align-items-center">
                            <span class="text-muted small fw-semibold">Total Attendees</span>
                            <i class="bi bi-person-badge fs-4 text-info"></i>
                        </div>
                        <h2 class="fw-bold mt-2 mb-0"><c:out value="${statistics.totalAttendees}"/></h2>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="admin-card p-3">
                        <div class="d-flex justify-content-between align-items-center">
                            <span class="text-muted small fw-semibold">Total Registrations</span>
                            <i class="bi bi-ticket-perforated fs-4 text-success"></i>
                        </div>
                        <h2 class="fw-bold mt-2 mb-0"><c:out value="${statistics.totalRegistrations}"/></h2>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="admin-card p-3">
                        <div class="d-flex justify-content-between align-items-center">
                            <span class="text-muted small fw-semibold">Total Events</span>
                            <i class="bi bi-calendar3 fs-4 text-dark"></i>
                        </div>
                        <h2 class="fw-bold mt-2 mb-0"><c:out value="${statistics.totalEvents}"/></h2>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="admin-card p-3">
                        <div class="d-flex justify-content-between align-items-center">
                            <span class="text-muted small fw-semibold">Pending Events</span>
                            <i class="bi bi-hourglass-split fs-4 text-warning"></i>
                        </div>
                        <h2 class="fw-bold mt-2 mb-0 text-warning"><c:out value="${statistics.pendingEvents}"/></h2>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="admin-card p-3">
                        <div class="d-flex justify-content-between align-items-center">
                            <span class="text-muted small fw-semibold">Approved Events</span>
                            <i class="bi bi-check-circle fs-4 text-success"></i>
                        </div>
                        <h2 class="fw-bold mt-2 mb-0 text-success"><c:out value="${statistics.approvedEvents}"/></h2>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="admin-card p-3">
                        <div class="d-flex justify-content-between align-items-center">
                            <span class="text-muted small fw-semibold">Rejected Events</span>
                            <i class="bi bi-x-circle fs-4 text-danger"></i>
                        </div>
                        <h2 class="fw-bold mt-2 mb-0 text-danger"><c:out value="${statistics.rejectedEvents}"/></h2>
                    </div>
                </div>
            </div>

            <!-- Charts Row -->
            <div class="row g-4 mb-4">
                <div class="col-lg-6">
                    <div class="admin-card p-4 h-100">
                        <h6 class="fw-bold mb-3">Event Approval Breakdown</h6>
                        <div style="height:240px;"><canvas id="eventChart"></canvas></div>
                    </div>
                </div>
                <div class="col-lg-6">
                    <div class="admin-card p-4 h-100">
                        <h6 class="fw-bold mb-3">Registrations Breakdown</h6>
                        <div style="height:240px;"><canvas id="regChart"></canvas></div>
                    </div>
                </div>
            </div>

            <!-- Additional Sections: Recent Users, Recent Events, Recent Admin Activities -->
            <div class="row g-4">
                <div class="col-lg-4">
                    <div class="admin-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h6 class="fw-bold mb-0">Recently Registered Users</h6>
                            <a href="${pageContext.request.contextPath}/admin/users" class="small">View all</a>
                        </div>
                        <c:choose>
                            <c:when test="${not empty recentUsers}">
                                <div class="list-group list-group-flush">
                                    <c:forEach var="u" items="${recentUsers}">
                                        <a href="${pageContext.request.contextPath}/admin/users/${u.id}"
                                           class="list-group-item list-group-item-action px-0 d-flex justify-content-between align-items-center">
                                            <div>
                                                <div class="fw-semibold small"><c:out value="${u.fullName}"/></div>
                                                <small class="text-muted"><c:out value="${u.email}"/></small>
                                            </div>
                                            <span class="badge bg-secondary-subtle text-dark"><c:out value="${u.role}"/></span>
                                        </a>
                                    </c:forEach>
                                </div>
                            </c:when>
                            <c:otherwise><p class="text-muted small mb-0">No users registered yet.</p></c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <div class="col-lg-4">
                    <div class="admin-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h6 class="fw-bold mb-0">Recently Created Events</h6>
                            <a href="${pageContext.request.contextPath}/admin/events" class="small">View all</a>
                        </div>
                        <c:choose>
                            <c:when test="${not empty recentEvents}">
                                <div class="list-group list-group-flush">
                                    <c:forEach var="e" items="${recentEvents}">
                                        <a href="${pageContext.request.contextPath}/admin/events/${e.id}"
                                           class="list-group-item list-group-item-action px-0 d-flex justify-content-between align-items-center">
                                            <div>
                                                <div class="fw-semibold small"><c:out value="${e.title}"/></div>
                                                <small class="text-muted"><c:out value="${e.category}"/> &middot; <c:out value="${e.location}"/></small>
                                            </div>
                                            <span class="badge ${e.status == 'APPROVED' ? 'bg-success' : (e.status == 'REJECTED' ? 'bg-danger' : 'bg-warning text-dark')}">
                                                <c:out value="${e.status}"/>
                                            </span>
                                        </a>
                                    </c:forEach>
                                </div>
                            </c:when>
                            <c:otherwise><p class="text-muted small mb-0">No events created yet.</p></c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <div class="col-lg-4">
                    <div class="admin-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h6 class="fw-bold mb-0">Recent Admin Activities</h6>
                            <a href="${pageContext.request.contextPath}/admin/logs" class="small">View all</a>
                        </div>
                        <c:choose>
                            <c:when test="${not empty recentLogs}">
                                <div class="list-group list-group-flush">
                                    <c:forEach var="log" items="${recentLogs}" end="4">
                                        <div class="list-group-item px-0">
                                            <div class="d-flex justify-content-between">
                                                <span class="badge bg-primary-subtle text-primary"><c:out value="${log.actionType}"/></span>
                                                <small class="text-muted"><c:out value="${log.createdAt}"/></small>
                                            </div>
                                            <div class="small mt-1"><c:out value="${log.description}"/></div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:when>
                            <c:otherwise><p class="text-muted small mb-0">No admin actions recorded yet.</p></c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    new Chart(document.getElementById("eventChart"), {
        type: "bar",
        data: {
            labels: ["Approved", "Pending", "Rejected"],
            datasets: [{
                label: "Events",
                data: [
                    Number("${statistics.approvedEvents}") || 0,
                    Number("${statistics.pendingEvents}") || 0,
                    Number("${statistics.rejectedEvents}") || 0
                ],
                backgroundColor: ["#16a34a", "#f59e0b", "#dc2626"],
                borderRadius: 6
            }]
        },
        options: { maintainAspectRatio: false, scales: { y: { beginAtZero: true, ticks: { precision: 0 } } } }
    });

    new Chart(document.getElementById("regChart"), {
        type: "doughnut",
        data: {
            labels: ["Active", "Cancelled"],
            datasets: [{
                data: [
                    Number("${statistics.activeRegistrations}") || 0,
                    Number("${statistics.cancelledRegistrations}") || 0
                ],
                backgroundColor: ["#2563eb", "#dc2626"]
            }]
        },
        options: { maintainAspectRatio: false }
    });
</script>

</body>
</html>
