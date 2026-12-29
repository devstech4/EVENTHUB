<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Registration Management - EventHub Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
</head>
<body>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/WEB-INF/views/admin/admin-sidebar.jsp">
            <jsp:param name="active" value="registrations"/>
        </jsp:include>

        <div class="col-lg-10 p-4">
            <h2 class="fw-bold mb-1">Registration Management</h2>
            <p class="text-muted mb-4">Inspect all event bookings, search attendees, filter by event/status, and cancel when needed.</p>

            <c:if test="${not empty successMessage}">
                <div class="alert alert-success"><c:out value="${successMessage}"/></div>
            </c:if>
            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
            </c:if>

            <div class="admin-card p-3 mb-4">
                <form method="get" action="${pageContext.request.contextPath}/admin/registrations" class="row g-2 align-items-end">
                    <div class="col-md-4">
                        <label class="form-label small fw-semibold">Search Registrations</label>
                        <input type="text" name="keyword" class="form-control" value="<c:out value='${keyword}'/>"
                               placeholder="Participant, email, code, or event...">
                    </div>
                    <div class="col-md-3">
                        <label class="form-label small fw-semibold">Filter by Event</label>
                        <select name="eventId" class="form-select">
                            <option value="">All Events</option>
                            <c:forEach var="ev" items="${events}">
                                <option value="${ev.id}" ${selectedEventId == ev.id ? 'selected' : ''}>
                                    <c:out value="${ev.title}"/>
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-md-3">
                        <label class="form-label small fw-semibold">Registration Status</label>
                        <select name="status" class="form-select">
                            <option value="">All Statuses</option>
                            <option value="REGISTERED" ${selectedStatus == 'REGISTERED' ? 'selected' : ''}>REGISTERED</option>
                            <option value="CANCELLED" ${selectedStatus == 'CANCELLED' ? 'selected' : ''}>CANCELLED</option>
                        </select>
                    </div>
                    <div class="col-md-2 d-flex gap-2">
                        <button type="submit" class="btn btn-primary w-100">Filter</button>
                        <a href="${pageContext.request.contextPath}/admin/registrations" class="btn btn-outline-secondary">Reset</a>
                    </div>
                </form>
            </div>

            <div class="admin-card p-4">
                <div class="table-responsive">
                    <table class="table table-hover align-middle">
                        <thead class="table-light">
                            <tr>
                                <th>Code</th>
                                <th>Participant</th>
                                <th>Event</th>
                                <th>Ticket</th>
                                <th>Status</th>
                                <th>Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty registrations}">
                                    <tr><td colspan="7" class="text-center text-muted py-4">No registrations found.</td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="r" items="${registrations}">
                                        <tr>
                                            <td class="font-monospace small"><c:out value="${r.registrationCode}"/></td>
                                            <td>
                                                <div class="fw-semibold">
                                                    <c:out value="${not empty r.attendee ? r.attendee.fullName : r.attendeeName}"/>
                                                </div>
                                                <small class="text-muted">
                                                    <c:out value="${not empty r.attendee ? r.attendee.email : r.attendeeEmail}"/>
                                                </small>
                                            </td>
                                            <td>
                                                <a href="${pageContext.request.contextPath}/admin/events/${r.event.id}">
                                                    <c:out value="${r.event.title}"/>
                                                </a>
                                            </td>
                                            <td><span class="badge bg-info-subtle text-dark"><c:out value="${not empty r.ticketCategory ? r.ticketCategory.name : 'General'}"/></span></td>
                                            <td>
                                                <span class="badge ${r.status == 'REGISTERED' ? 'bg-success' : 'bg-danger'}">
                                                    <c:out value="${r.status}"/>
                                                </span>
                                            </td>
                                            <td class="small text-muted"><c:out value="${r.registeredAt}"/></td>
                                            <td>
                                                <div class="d-flex gap-1">
                                                    <a href="${pageContext.request.contextPath}/admin/registrations/${r.id}"
                                                       class="btn btn-sm btn-outline-primary">Booking</a>
                                                    <c:if test="${r.status == 'REGISTERED'}">
                                                        <form method="post" action="${pageContext.request.contextPath}/admin/registrations/${r.id}/cancel"
                                                              class="d-inline" onsubmit="return confirm('Cancel this registration?');">
                                                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                            <input type="hidden" name="redirectTo" value="/admin/registrations">
                                                            <button type="submit" class="btn btn-sm btn-outline-danger">Cancel</button>
                                                        </form>
                                                    </c:if>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

</body>
</html>
