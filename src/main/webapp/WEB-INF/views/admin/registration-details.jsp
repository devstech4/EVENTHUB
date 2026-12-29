<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Booking Details - EventHub Admin</title>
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
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h2 class="fw-bold mb-0">Booking Details (<c:out value="${registration.registrationCode}"/>)</h2>
                <a href="${pageContext.request.contextPath}/admin/registrations" class="btn btn-outline-secondary">Back to Registrations</a>
            </div>

            <div class="row g-4 mb-4">
                <div class="col-md-6">
                    <div class="admin-card p-4 h-100">
                        <h5 class="fw-bold mb-3">Attendee Details</h5>
                        <p class="mb-1"><strong>Name:</strong> <c:out value="${not empty registration.attendee ? registration.attendee.fullName : registration.attendeeName}"/></p>
                        <p class="mb-1"><strong>Email:</strong> <c:out value="${not empty registration.attendee ? registration.attendee.email : registration.attendeeEmail}"/></p>
                        <p class="mb-1"><strong>Phone:</strong> <c:out value="${registration.attendeePhone}"/></p>
                        <p class="mb-0"><strong>Type:</strong> ${not empty registration.attendee ? 'Registered User' : 'Guest Visitor'}</p>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="admin-card p-4 h-100">
                        <h5 class="fw-bold mb-3">Event &amp; Ticket Details</h5>
                        <p class="mb-1"><strong>Event:</strong> <a href="${pageContext.request.contextPath}/admin/events/${registration.event.id}"><c:out value="${registration.event.title}"/></a></p>
                        <p class="mb-1"><strong>Ticket Category:</strong> <c:out value="${not empty registration.ticketCategory ? registration.ticketCategory.name : 'General'}"/></p>
                        <p class="mb-1"><strong>Status:</strong> <span class="badge ${registration.status == 'REGISTERED' ? 'bg-success' : 'bg-danger'}"><c:out value="${registration.status}"/></span></p>
                        <p class="mb-0"><strong>Registered At:</strong> <c:out value="${registration.registeredAt}"/></p>
                    </div>
                </div>
            </div>

            <div class="admin-card p-4">
                <h5 class="fw-bold mb-3">Submitted Registration Answers</h5>
                <c:choose>
                    <c:when test="${empty answers}">
                        <p class="text-muted mb-0">No custom form answers recorded for this booking.</p>
                    </c:when>
                    <c:otherwise>
                        <table class="table table-bordered">
                            <tbody>
                                <c:forEach var="a" items="${answers}">
                                    <tr>
                                        <th class="bg-light w-35"><c:out value="${a.formField.label}"/></th>
                                        <td><c:out value="${a.answer}"/></td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

</body>
</html>
