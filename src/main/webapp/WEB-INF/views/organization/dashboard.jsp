<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Organizer Dashboard - EventHub</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    <style>
        body { background: #f4f6f9; font-family: 'Segoe UI', Arial, sans-serif; }
        .sidebar { min-height: 100vh; background: #172554; color: white; padding: 25px 15px; }
        .sidebar a { display: block; color: white; text-decoration: none; padding: 11px 12px; margin-bottom: 6px; border-radius: 8px; }
        .sidebar a:hover, .sidebar a.active { background: #1e40af; }
        .main-content { padding: 28px; }
        .stat-card { border: none; border-radius: 12px; padding: 20px; height: 100%; box-shadow: 0 3px 12px rgba(0,0,0,0.05); }
        .stat-icon { font-size: 26px; margin-bottom: 10px; }
        .stat-number { font-size: 28px; font-weight: 700; }
        .panel-card { border: none; border-radius: 12px; background: white; box-shadow: 0 3px 12px rgba(0,0,0,0.05); }
        .logout-button { width: 100%; text-align: left; background: transparent; border: none; color: white; padding: 11px 12px; border-radius: 8px; }
        .logout-button:hover { background: #1e40af; }
        .org-logo { width: 48px; height: 48px; object-fit: cover; border-radius: 10px; }
    </style>
</head>
<body>

<div class="container-fluid">
    <div class="row">

        <!-- Sidebar -->
        <div class="col-md-2 sidebar">
            <h4 class="mb-4 fw-bold">
                <i class="bi bi-calendar-event me-1"></i> EventHub
            </h4>

            <a href="${pageContext.request.contextPath}/organization/dashboard" class="active">
                <i class="bi bi-speedometer2 me-2"></i> Dashboard
            </a>
            <a href="${pageContext.request.contextPath}/organization/manage-events">
                <i class="bi bi-calendar3 me-2"></i> Manage Events
            </a>
            <a href="${pageContext.request.contextPath}/organization/create-event">
                <i class="bi bi-plus-circle me-2"></i> Create Event
            </a>
            <a href="${pageContext.request.contextPath}/events">
                <i class="bi bi-globe me-2"></i> Public Directory
            </a>

            <hr class="border-secondary">

            <form action="${pageContext.request.contextPath}/logout" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                <button type="submit" class="logout-button">
                    <i class="bi bi-box-arrow-right me-2"></i> Logout
                </button>
            </form>
        </div>

        <!-- Main Content -->
        <div class="col-md-10 main-content">

            <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
                <div class="d-flex align-items-center gap-3">
                    <c:if test="${not empty organization and not empty organization.logoUrl}">
                        <img src="${pageContext.request.contextPath}${organization.logoUrl}"
                             alt="Organization logo" class="org-logo shadow-sm">
                    </c:if>
                    <div>
                        <h2 class="fw-bold mb-1">
                            <c:choose>
                                <c:when test="${not empty organization}">
                                    <c:out value="${organization.organizationName}"/> Dashboard
                                </c:when>
                                <c:otherwise>
                                    Organizer Dashboard
                                </c:otherwise>
                            </c:choose>
                        </h2>
                        <p class="text-muted mb-0">
                            Welcome, <strong><c:out value="${organizer.fullName}"/></strong>.
                            Manage your events, landing pages, ticket tiers, and registrations.
                        </p>
                    </div>
                </div>

                <a href="${pageContext.request.contextPath}/organization/create-event"
                   class="btn btn-primary btn-lg">
                    <i class="bi bi-plus-lg me-1"></i> Create New Event
                </a>
            </div>

            <!-- Summary Statistics -->
            <div class="row g-3 mb-4">
                <div class="col-md-3">
                    <div class="card stat-card">
                        <div class="stat-icon text-primary"><i class="bi bi-calendar-event"></i></div>
                        <p class="text-muted mb-1">Total Events Created</p>
                        <div class="stat-number"><c:out value="${statistics.totalEvents}"/></div>
                    </div>
                </div>

                <div class="col-md-3">
                    <div class="card stat-card">
                        <div class="stat-icon text-success"><i class="bi bi-broadcast"></i></div>
                        <p class="text-muted mb-1">Active Published Events</p>
                        <div class="stat-number"><c:out value="${statistics.activeEvents}"/></div>
                    </div>
                </div>

                <div class="col-md-3">
                    <div class="card stat-card">
                        <div class="stat-icon text-info"><i class="bi bi-people"></i></div>
                        <p class="text-muted mb-1">Total Registrations</p>
                        <div class="stat-number"><c:out value="${statistics.totalRegistrations}"/></div>
                    </div>
                </div>

                <div class="col-md-3">
                    <div class="card stat-card">
                        <div class="stat-icon text-warning"><i class="bi bi-person-check"></i></div>
                        <p class="text-muted mb-1">Active Registrations</p>
                        <div class="stat-number"><c:out value="${statistics.activeRegistrations}"/></div>
                    </div>
                </div>
            </div>

            <!-- Upcoming & Past Events -->
            <div class="row g-4 mb-4">
                <div class="col-lg-6">
                    <div class="card panel-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h5 class="fw-bold mb-0"><i class="bi bi-calendar-check text-primary me-2"></i>Upcoming Events</h5>
                            <a href="${pageContext.request.contextPath}/organization/manage-events" class="small">View All</a>
                        </div>
                        <c:choose>
                            <c:when test="${not empty upcomingEvents}">
                                <div class="list-group list-group-flush">
                                    <c:forEach var="evt" items="${upcomingEvents}" end="4">
                                        <div class="list-group-item px-0 d-flex justify-content-between align-items-center">
                                            <div>
                                                <div class="fw-semibold"><c:out value="${evt.title}"/></div>
                                                <small class="text-muted">
                                                    <c:out value="${evt.eventDate}"/> &middot; <c:out value="${evt.location}"/>
                                                </small>
                                            </div>
                                            <div class="d-flex gap-1">
                                                <a href="${pageContext.request.contextPath}/organization/events/${evt.id}/landing-page"
                                                   class="btn btn-sm btn-outline-primary">Builder</a>
                                                <a href="${pageContext.request.contextPath}/organization/event-registrations/${evt.id}"
                                                   class="btn btn-sm btn-outline-secondary">Attendees</a>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <p class="text-muted mb-0">No upcoming events yet. Create one to get started!</p>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <div class="col-lg-6">
                    <div class="card panel-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h5 class="fw-bold mb-0"><i class="bi bi-clock-history text-secondary me-2"></i>Past Events</h5>
                            <span class="badge bg-light text-dark"><c:out value="${pastEvents.size()}"/></span>
                        </div>
                        <c:choose>
                            <c:when test="${not empty pastEvents}">
                                <div class="list-group list-group-flush">
                                    <c:forEach var="evt" items="${pastEvents}" end="4">
                                        <div class="list-group-item px-0 d-flex justify-content-between align-items-center">
                                            <div>
                                                <div class="fw-semibold"><c:out value="${evt.title}"/></div>
                                                <small class="text-muted">
                                                    <c:out value="${evt.eventDate}"/> &middot; <c:out value="${evt.location}"/>
                                                </small>
                                            </div>
                                            <a href="${pageContext.request.contextPath}/organization/event-registrations/${evt.id}"
                                               class="btn btn-sm btn-outline-secondary">View Report</a>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <p class="text-muted mb-0">No past events recorded.</p>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>

            <!-- Recent Registrations & Charts -->
            <div class="row g-4">
                <div class="col-lg-7">
                    <div class="card panel-card p-4 h-100">
                        <h5 class="fw-bold mb-3"><i class="bi bi-person-lines-fill text-success me-2"></i>Recent Registrations</h5>
                        <c:choose>
                            <c:when test="${not empty recentRegistrations}">
                                <div class="table-responsive">
                                    <table class="table table-sm align-middle mb-0">
                                        <thead class="table-light">
                                            <tr>
                                                <th>Participant</th>
                                                <th>Event</th>
                                                <th>Ticket</th>
                                                <th>Status</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="reg" items="${recentRegistrations}">
                                                <tr>
                                                    <td>
                                                        <div class="fw-semibold">
                                                            <c:choose>
                                                                <c:when test="${not empty reg.attendee}">
                                                                    <c:out value="${reg.attendee.fullName}"/>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <c:out value="${reg.attendeeName}"/>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </div>
                                                        <small class="text-muted"><c:out value="${reg.registrationCode}"/></small>
                                                    </td>
                                                    <td><c:out value="${reg.event.title}"/></td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${not empty reg.ticketCategory}">
                                                                <span class="badge bg-info-subtle text-dark"><c:out value="${reg.ticketCategory.name}"/></span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="text-muted">General</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td>
                                                        <span class="badge ${reg.status == 'REGISTERED' ? 'bg-success' : 'bg-danger'}">
                                                            <c:out value="${reg.status}"/>
                                                        </span>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <p class="text-muted mb-0">No registrations yet. Publish your event landing page to start collecting attendees.</p>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <div class="col-lg-5">
                    <div class="card panel-card p-4 h-100">
                        <h5 class="fw-bold mb-3">Registration Summary</h5>
                        <canvas id="registrationChart"></canvas>
                    </div>
                </div>
            </div>

        </div>
    </div>
</div>

<script>
    const activeRegistrations = Number("${statistics.activeRegistrations}") || 0;
    const cancelledRegistrations = Number("${statistics.cancelledRegistrations}") || 0;

    new Chart(document.getElementById("registrationChart"), {
        type: "doughnut",
        data: {
            labels: ["Active", "Cancelled"],
            datasets: [{
                data: [activeRegistrations, cancelledRegistrations],
                backgroundColor: ["#0d6efd", "#dc3545"]
            }]
        },
        options: { responsive: true }
    });
</script>

</body>
</html>
