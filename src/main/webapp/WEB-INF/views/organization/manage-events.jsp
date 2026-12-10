<%@ page language="java" contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Manage Events - EventHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/event.css">
</head>
<body class="bg-light">

<%@ include file="../common/navbar.jsp" %>

<div class="container py-5">

    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
            <h2 class="fw-bold mb-0">Manage My Events</h2>
            <p class="text-muted mb-0">Configure landing pages, registration forms, tickets, and attendees.</p>
        </div>
        <div class="d-flex gap-2">
            <a href="${pageContext.request.contextPath}/organization/dashboard" class="btn btn-outline-secondary">
                Back to Dashboard
            </a>
            <a href="${pageContext.request.contextPath}/organization/create-event" class="btn btn-primary">
                <i class="bi bi-plus-circle me-1"></i> Create Event
            </a>
        </div>
    </div>

    <c:if test="${not empty successMessage}">
        <div class="alert alert-success"><c:out value="${successMessage}"/></div>
    </c:if>
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
    </c:if>

    <c:choose>
        <c:when test="${empty events}">
            <div class="card border-0 shadow-sm p-5 text-center">
                <h5>No Events Created Yet</h5>
                <p class="text-muted">Create your first event to launch a public landing page and collect registrations.</p>
                <a href="${pageContext.request.contextPath}/organization/create-event" class="btn btn-primary">Create Event</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="table-responsive">
                <table class="table table-bordered table-hover bg-white align-middle shadow-sm">
                    <thead class="table-dark">
                        <tr>
                            <th>Event</th>
                            <th>Mode &amp; Location</th>
                            <th>Date</th>
                            <th>Publishing &amp; Registration</th>
                            <th>Builders &amp; Management</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="event" items="${events}">
                            <tr>
                                <td>
                                    <div class="fw-bold"><c:out value="${event.title}"/></div>
                                    <small class="text-muted"><c:out value="${event.category}"/> &middot; Cap: <c:out value="${event.capacity}"/></small>
                                </td>
                                <td>
                                    <span class="badge bg-secondary-subtle text-dark"><c:out value="${event.eventMode}"/></span>
                                    <div class="small mt-1"><c:out value="${event.location}"/></div>
                                </td>
                                <td class="small"><c:out value="${event.eventDate}"/></td>
                                <td>
                                    <div class="mb-1">
                                        <span class="badge ${event.landingPagePublished ? 'bg-success' : 'bg-warning text-dark'}">
                                            ${event.landingPagePublished ? 'Published' : 'Draft'}
                                        </span>
                                        <span class="badge ${event.registrationsClosed ? 'bg-danger' : 'bg-primary'}">
                                            ${event.registrationsClosed ? 'Closed' : 'Open'}
                                        </span>
                                    </div>
                                    <c:if test="${event.landingPagePublished and not empty event.slug}">
                                        <a href="${pageContext.request.contextPath}/event/${event.slug}"
                                           target="_blank" class="small text-decoration-none">
                                            <i class="bi bi-box-arrow-up-right"></i> /event/<c:out value="${event.slug}"/>
                                        </a>
                                    </c:if>
                                </td>
                                <td>
                                    <div class="d-flex flex-wrap gap-1">
                                        <a href="${pageContext.request.contextPath}/organization/events/${event.id}/landing-page"
                                           class="btn btn-sm btn-primary">Landing Page</a>
                                        <a href="${pageContext.request.contextPath}/organization/events/${event.id}/form-builder"
                                           class="btn btn-sm btn-outline-primary">Form</a>
                                        <a href="${pageContext.request.contextPath}/organization/events/${event.id}/tickets"
                                           class="btn btn-sm btn-outline-primary">Tickets</a>
                                        <a href="${pageContext.request.contextPath}/organization/event-registrations/${event.id}"
                                           class="btn btn-sm btn-info text-dark">Attendees</a>
                                        <a href="${pageContext.request.contextPath}/organization/edit-event/${event.id}"
                                           class="btn btn-sm btn-warning">Edit</a>

                                        <form action="${pageContext.request.contextPath}/organization/events/${event.id}/toggle-publish"
                                              method="post" class="d-inline">
                                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                            <button type="submit" class="btn btn-sm btn-outline-success">
                                                ${event.landingPagePublished ? 'Unpublish' : 'Publish'}
                                            </button>
                                        </form>

                                        <form action="${pageContext.request.contextPath}/organization/events/${event.id}/toggle-registrations"
                                              method="post" class="d-inline">
                                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                            <button type="submit" class="btn btn-sm btn-outline-secondary">
                                                ${event.registrationsClosed ? 'Reopen Reg' : 'Close Reg'}
                                            </button>
                                        </form>

                                        <form action="${pageContext.request.contextPath}/organization/delete-event/${event.id}"
                                              method="post" class="d-inline"
                                              onsubmit="return confirm('Are you sure you want to delete this event?');">
                                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                            <button type="submit" class="btn btn-sm btn-danger">Delete</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>

</div>

</body>
</html>
