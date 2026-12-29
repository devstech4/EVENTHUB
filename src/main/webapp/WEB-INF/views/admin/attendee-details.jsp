<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Attendee Profile - EventHub Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
</head>
<body>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/WEB-INF/views/admin/admin-sidebar.jsp">
            <jsp:param name="active" value="attendees"/>
        </jsp:include>

        <div class="col-lg-10 p-4">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h2 class="fw-bold mb-0">Attendee Profile</h2>
                <a href="${pageContext.request.contextPath}/admin/attendees" class="btn btn-outline-secondary">Back to Attendees</a>
            </div>

            <div class="admin-card p-4 mb-4">
                <h4 class="fw-bold"><c:out value="${attendee.fullName}"/></h4>
                <p class="mb-1"><strong>Email:</strong> <c:out value="${attendee.email}"/></p>
                <p class="mb-1"><strong>Status:</strong> <span class="badge ${attendee.enabled ? 'bg-success' : 'bg-danger'}">${attendee.enabled ? 'Active' : 'Inactive'}</span></p>
                <p class="mb-0"><strong>Joined:</strong> <c:out value="${attendee.createdAt}"/></p>
            </div>

            <div class="admin-card p-4">
                <h5 class="fw-bold mb-3">Registration History (${registrations.size()})</h5>
                <c:choose>
                    <c:when test="${empty registrations}">
                        <p class="text-muted mb-0">No event registrations found for this attendee.</p>
                    </c:when>
                    <c:otherwise>
                        <div class="table-responsive">
                            <table class="table table-bordered align-middle">
                                <thead class="table-light">
                                    <tr>
                                        <th>Code</th>
                                        <th>Event</th>
                                        <th>Ticket</th>
                                        <th>Status</th>
                                        <th>Date</th>
                                        <th>Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="r" items="${registrations}">
                                        <tr>
                                            <td class="font-monospace small"><c:out value="${r.registrationCode}"/></td>
                                            <td><c:out value="${r.event.title}"/></td>
                                            <td><c:out value="${not empty r.ticketCategory ? r.ticketCategory.name : 'General'}"/></td>
                                            <td><span class="badge ${r.status == 'REGISTERED' ? 'bg-success' : 'bg-danger'}"><c:out value="${r.status}"/></span></td>
                                            <td class="small"><c:out value="${r.registeredAt}"/></td>
                                            <td>
                                                <a href="${pageContext.request.contextPath}/admin/registrations/${r.id}"
                                                   class="btn btn-sm btn-outline-primary">View Booking</a>
                                            </td>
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
