<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Event Details - EventHub Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
</head>
<body>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/WEB-INF/views/admin/admin-sidebar.jsp">
            <jsp:param name="active" value="events"/>
        </jsp:include>

        <div class="col-lg-10 p-4">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h2 class="fw-bold mb-0"><c:out value="${event.title}"/></h2>
                <div class="d-flex gap-2">
                    <a href="${pageContext.request.contextPath}/admin/events/${event.id}/edit" class="btn btn-warning">Edit Event</a>
                    <a href="${pageContext.request.contextPath}/admin/events" class="btn btn-outline-secondary">Back to Events</a>
                </div>
            </div>

            <c:if test="${not empty successMessage}">
                <div class="alert alert-success"><c:out value="${successMessage}"/></div>
            </c:if>
            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
            </c:if>

            <div class="admin-card p-4 mb-4">
                <div class="row g-3">
                    <div class="col-md-3"><small class="text-muted d-block">Status</small><span class="badge bg-primary"><c:out value="${event.status}"/></span></div>
                    <div class="col-md-3"><small class="text-muted d-block">Category / Mode</small><strong><c:out value="${event.category}"/> (${event.eventMode})</strong></div>
                    <div class="col-md-3"><small class="text-muted d-block">Date</small><strong><c:out value="${event.eventDate}"/></strong></div>
                    <div class="col-md-3"><small class="text-muted d-block">Bookings / Capacity</small><strong>${activeCount} / ${event.capacity}</strong></div>
                    <div class="col-md-6"><small class="text-muted d-block">Location</small><span><c:out value="${event.location}"/></span></div>
                    <div class="col-md-6"><small class="text-muted d-block">Organizer</small>
                        <a href="${pageContext.request.contextPath}/admin/organizers/${event.organizer.id}">
                            <c:out value="${event.organizer.fullName}"/> (<c:out value="${event.organizer.email}"/>)
                        </a>
                    </div>
                    <div class="col-12"><small class="text-muted d-block">Description</small><p class="mb-0"><c:out value="${event.description}"/></p></div>
                    <c:if test="${not empty event.rejectionReason}">
                        <div class="col-12"><div class="alert alert-danger mb-0"><strong>Rejection Reason:</strong> <c:out value="${event.rejectionReason}"/></div></div>
                    </c:if>
                </div>
            </div>

            <div class="admin-card p-4">
                <h5 class="fw-bold mb-3">Registrations (${registrations.size()})</h5>
                <c:choose>
                    <c:when test="${empty registrations}">
                        <p class="text-muted mb-0">No registrations yet.</p>
                    </c:when>
                    <c:otherwise>
                        <div class="table-responsive">
                            <table class="table table-sm align-middle">
                                <thead class="table-light">
                                    <tr><th>Code</th><th>Participant</th><th>Ticket</th><th>Status</th><th>Action</th></tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="r" items="${registrations}">
                                        <tr>
                                            <td class="font-monospace small"><c:out value="${r.registrationCode}"/></td>
                                            <td><c:out value="${not empty r.attendee ? r.attendee.fullName : r.attendeeName}"/></td>
                                            <td><c:out value="${not empty r.ticketCategory ? r.ticketCategory.name : 'General'}"/></td>
                                            <td><span class="badge ${r.status == 'REGISTERED' ? 'bg-success' : 'bg-danger'}"><c:out value="${r.status}"/></span></td>
                                            <td><a href="${pageContext.request.contextPath}/admin/registrations/${r.id}" class="btn btn-sm btn-outline-primary">Booking</a></td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

</body>
</html>
