<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Event Management &amp; Participants | EventHub</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    <style>
        body { background: #f5f7fb; font-family: 'Segoe UI', Arial, sans-serif; }
        .page-container { max-width: 1240px; margin: 36px auto; }
        .content-card { background: white; border-radius: 14px; padding: 24px; box-shadow: 0 3px 15px rgba(0,0,0,0.05); }
    </style>
</head>
<body>

<div class="container page-container">

    <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
        <div>
            <h2 class="fw-bold mb-1">
                <i class="bi bi-people-fill text-primary"></i>
                <c:out value="${not empty event ? event.title : 'Event'}"/> &mdash; Participants
            </h2>
            <p class="text-muted mb-0">
                <c:if test="${not empty event}">
                    <c:out value="${event.location}"/> &middot; <c:out value="${event.eventDate}"/>
                </c:if>
            </p>
        </div>

        <div class="d-flex flex-wrap gap-2">
            <a href="${pageContext.request.contextPath}/organization/events/${eventId}/registrations/export"
               class="btn btn-success">
                <i class="bi bi-file-earmark-spreadsheet me-1"></i> Export CSV
            </a>
            <a href="${pageContext.request.contextPath}/organization/manage-events"
               class="btn btn-outline-secondary">
                <i class="bi bi-arrow-left me-1"></i> Back to Events
            </a>
        </div>
    </div>

    <!-- Per-Event Stats -->
    <div class="row g-3 mb-4">
        <div class="col-md-4">
            <div class="content-card h-100">
                <small class="text-muted text-uppercase">Total Active Registrations</small>
                <div class="fs-2 fw-bold text-primary"><c:out value="${totalActive}"/></div>
            </div>
        </div>
        <div class="col-md-4">
            <div class="content-card h-100">
                <small class="text-muted text-uppercase">Seats Remaining</small>
                <div class="fs-2 fw-bold text-success"><c:out value="${seatsRemaining}"/></div>
            </div>
        </div>
        <div class="col-md-4">
            <div class="content-card h-100">
                <small class="text-muted text-uppercase d-block mb-2">Per Ticket Category</small>
                <c:forEach var="t" items="${tickets}">
                    <div class="d-flex justify-content-between small mb-1">
                        <span><c:out value="${t.name}"/></span>
                        <strong>${usedMap[t.id]} / ${t.quantity} (${remainingMap[t.id]} left)</strong>
                    </div>
                </c:forEach>
                <c:if test="${empty tickets}">
                    <span class="text-muted small">No ticket categories configured.</span>
                </c:if>
            </div>
        </div>
    </div>

    <!-- Registrations Over Time Chart -->
    <c:if test="${not empty chartLabels}">
        <div class="content-card mb-4">
            <h5 class="fw-bold mb-3">Registrations Over Time</h5>
            <canvas id="regTimelineChart" height="75"></canvas>
        </div>
    </c:if>

    <!-- Search & Filter -->
    <div class="content-card mb-4">
        <form method="get" action="${pageContext.request.contextPath}/organization/event-registrations/${eventId}" class="row g-3 align-items-end">
            <div class="col-md-4">
                <label class="form-label fw-semibold small">Search (Name, Email, Phone, Code)</label>
                <input type="text" name="keyword" class="form-control"
                       value="<c:out value='${keyword}'/>" placeholder="Search participant...">
            </div>
            <div class="col-md-3">
                <label class="form-label fw-semibold small">Ticket Category</label>
                <select name="ticketCategoryId" class="form-select">
                    <option value="">All Categories</option>
                    <c:forEach var="t" items="${tickets}">
                        <option value="${t.id}" ${selectedTicketCategoryId == t.id ? 'selected' : ''}>
                            <c:out value="${t.name}"/>
                        </option>
                    </c:forEach>
                </select>
            </div>
            <div class="col-md-3">
                <label class="form-label fw-semibold small">Registration Date</label>
                <input type="date" name="regDate" class="form-control" value="<c:out value='${regDate}'/>">
            </div>
            <div class="col-md-2 d-flex gap-2">
                <button type="submit" class="btn btn-primary w-100">Filter</button>
                <a href="${pageContext.request.contextPath}/organization/event-registrations/${eventId}"
                   class="btn btn-outline-secondary">Reset</a>
            </div>
        </form>
    </div>

    <!-- Participants Table -->
    <div class="content-card">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h5 class="mb-0 fw-bold">Registered Participants</h5>
            <span class="badge bg-primary"><c:out value="${registrations.size()}"/> Records</span>
        </div>

        <c:choose>
            <c:when test="${not empty registrations}">
                <div class="table-responsive">
                    <table class="table table-bordered table-hover align-middle">
                        <thead class="table-light">
                            <tr>
                                <th>Code</th>
                                <th>Participant</th>
                                <th>Phone</th>
                                <th>Ticket</th>
                                <th>Status</th>
                                <th>Registered At</th>
                                <th>Details</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${registrations}" var="registration">
                                <tr>
                                    <td class="font-monospace small">
                                        <c:out value="${not empty registration.registrationCode ? registration.registrationCode : '#'.concat(registration.id)}"/>
                                    </td>
                                    <td>
                                        <div class="fw-semibold">
                                            <c:choose>
                                                <c:when test="${not empty registration.attendee}">
                                                    <c:out value="${registration.attendee.fullName}"/>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:out value="${registration.attendeeName}"/>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                        <small class="text-muted">
                                            <c:choose>
                                                <c:when test="${not empty registration.attendee}">
                                                    <c:out value="${registration.attendee.email}"/>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:out value="${registration.attendeeEmail}"/>
                                                </c:otherwise>
                                            </c:choose>
                                        </small>
                                    </td>
                                    <td class="small"><c:out value="${registration.attendeePhone}"/></td>
                                    <td>
                                        <span class="badge bg-info-subtle text-dark">
                                            <c:out value="${not empty registration.ticketCategory ? registration.ticketCategory.name : 'General'}"/>
                                        </span>
                                    </td>
                                    <td>
                                        <span class="badge ${registration.status == 'REGISTERED' ? 'bg-success' : 'bg-danger'}">
                                            <c:out value="${registration.status}"/>
                                        </span>
                                    </td>
                                    <td class="small"><c:out value="${registration.registeredAt}"/></td>
                                    <td>
                                        <a href="${pageContext.request.contextPath}/organization/registration/${registration.id}/answers"
                                           class="btn btn-sm btn-outline-primary">View Answers</a>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:when>
            <c:otherwise>
                <div class="text-center py-5 text-muted">
                    <i class="bi bi-person-x fs-1 d-block mb-2"></i>
                    No matching participants found.
                </div>
            </c:otherwise>
        </c:choose>
    </div>

</div>

<c:if test="${not empty chartLabels}">
<script>
    const labels = [<c:forEach var="l" items="${chartLabels}" varStatus="s">"${l}"${!s.last ? ',' : ''}</c:forEach>];
    const values = [<c:forEach var="v" items="${chartValues}" varStatus="s">${v}${!s.last ? ',' : ''}</c:forEach>];
    new Chart(document.getElementById("regTimelineChart"), {
        type: "line",
        data: {
            labels: labels,
            datasets: [{
                label: "Registrations",
                data: values,
                borderColor: "#2563eb",
                backgroundColor: "rgba(37,99,235,0.12)",
                fill: true,
                tension: 0.3
            }]
        },
        options: { responsive: true, scales: { y: { beginAtZero: true, ticks: { precision: 0 } } } }
    });
</script>
</c:if>

</body>
</html>
