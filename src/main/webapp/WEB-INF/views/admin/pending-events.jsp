
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Pending Events - EventHub</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">
</head>

<body class="bg-light">

<div class="container py-5">

    <div class="d-flex justify-content-between align-items-center mb-4">

        <h2>Pending Event Approvals</h2>

        <a href="${pageContext.request.contextPath}/admin/dashboard"
           class="btn btn-secondary">
            Back to Dashboard
        </a>

    </div>

    <c:if test="${not empty successMessage}">
        <div class="alert alert-success">
            <c:out value="${successMessage}"/>
        </div>
    </c:if>

    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger">
            <c:out value="${errorMessage}"/>
        </div>
    </c:if>

    <div class="card shadow-sm">

        <div class="card-body">

            <div class="table-responsive">

                <table class="table table-bordered table-hover align-middle">

                    <thead class="table-dark">
                        <tr>
                            <th>#</th>
                            <th>Event Title</th>
                            <th>Category</th>
                            <th>Location</th>
                            <th>Event Date</th>
                            <th>Capacity</th>
                            <th>Actions</th>
                        </tr>
                    </thead>

                    <tbody>

                        <c:choose>

                            <c:when test="${empty events}">
                                <tr>
                                    <td colspan="7" class="text-center">
                                        No pending events available.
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

                                            <div class="d-flex gap-2">

                                                <form method="post"
                                                      action="${pageContext.request.contextPath}/admin/approve-event/${event.id}">

                                                    <input type="hidden"
                                                           name="${_csrf.parameterName}"
                                                           value="${_csrf.token}">

                                                    <button type="submit"
                                                            class="btn btn-success btn-sm">
                                                        Approve
                                                    </button>

                                                </form>

                                                <form method="post"
                                                      action="${pageContext.request.contextPath}/admin/reject-event/${event.id}"
                                                      onsubmit="return confirm('Are you sure you want to reject this event?');">

                                                    <input type="hidden"
                                                           name="${_csrf.parameterName}"
                                                           value="${_csrf.token}">

                                                    <button type="submit"
                                                            class="btn btn-danger btn-sm">
                                                        Reject
                                                    </button>

                                                </form>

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

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>
