
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Manage Events - EventHub</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">
</head>

<body class="bg-light">

<div class="container py-5">

    <div class="d-flex justify-content-between align-items-center mb-4">

        <h2>Manage Events</h2>

        <a href="${pageContext.request.contextPath}/admin/dashboard"
           class="btn btn-secondary">
            Back to Dashboard
        </a>

    </div>

    <div class="card shadow-sm mb-4">
        <div class="card-body">

            <h5>Total Events</h5>

            <h2 class="text-primary">
                <c:out value="${totalEvents}"/>
            </h2>

        </div>
    </div>

    <div class="card shadow-sm">
        <div class="card-body">

            <h4 class="mb-3">All Events</h4>

            <div class="table-responsive">

                <table class="table table-bordered table-hover align-middle">

                    <thead class="table-dark">
                        <tr>
                            <th>#</th>
                            <th>Title</th>
                            <th>Category</th>
                            <th>Location</th>
                            <th>Event Date</th>
                            <th>Capacity</th>
                            <th>Details</th>
                            <th>Attendees</th>
                        </tr>
                    </thead>

                    <tbody>

                        <c:choose>

                            <c:when test="${empty events}">
                                <tr>
                                    <td colspan="8" class="text-center">
                                        No events found.
                                    </td>
                                </tr>
                            </c:when>

                            <c:otherwise>

                                <c:forEach var="event"
                                           items="${events}"
                                           varStatus="loop">

                                    <tr>

                                        <td>${loop.count}</td>

                                        <td>
                                            <c:out value="${event.title}"/>
                                        </td>

                                        <td>
                                            <c:out value="${event.category}"/>
                                        </td>

                                        <td>
                                            <c:out value="${event.location}"/>
                                        </td>

                                        <td>
                                            <c:out value="${event.eventDate}"/>
                                        </td>

                                        <td>
                                            <c:out value="${event.capacity}"/>
                                        </td>

                                        <td>
                                            <a href="${pageContext.request.contextPath}/events/${event.id}"
                                               class="btn btn-primary btn-sm">
                                                View
                                            </a>
                                        </td>

                                        <td>
                                            <a href="${pageContext.request.contextPath}/organization/event-registrations/${event.id}"
                                               class="btn btn-info btn-sm">
                                                Attendees
                                            </a>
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

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>
