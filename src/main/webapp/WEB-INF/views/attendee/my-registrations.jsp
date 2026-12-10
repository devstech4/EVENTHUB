
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>My Registrations - EventHub</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/event.css">
</head>

<body>

<jsp:include page="/WEB-INF/views/common/navbar.jsp"/>

<div class="container py-5">

    <h2 class="mb-4">My Registrations</h2>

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

    <c:choose>

        <c:when test="${empty registrations}">
            <div class="alert alert-info">
                You have not registered for any events yet.
                <a href="${pageContext.request.contextPath}/events">
                    Explore Events
                </a>
            </div>
        </c:when>

        <c:otherwise>

            <div class="table-responsive">

                <table class="table table-bordered table-hover align-middle">

                    <thead class="table-dark">
                        <tr>
                            <th>Event</th>
                            <th>Category</th>
                            <th>Location</th>
                            <th>Event Date</th>
                            <th>Registration Date</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                    </thead>

                    <tbody>

                        <c:forEach var="registration"
                                   items="${registrations}">

                            <tr>

                                <td>
                                    <c:out value="${registration.event.title}"/>
                                </td>

                                <td>
                                    <c:out value="${registration.event.category}"/>
                                </td>

                                <td>
                                    <c:out value="${registration.event.location}"/>
                                </td>

                                <td>
                                    <c:out value="${registration.event.eventDate}"/>
                                </td>

                                <td>
                                    <c:out value="${registration.registeredAt}"/>
                                </td>

                                <td>
                                    <c:choose>
                                        <c:when test="${registration.status == 'REGISTERED'}">
                                            <span class="badge bg-success">
                                                Registered
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary">
                                                Cancelled
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>

                                <td>

                                    <c:if test="${registration.status == 'REGISTERED'}">

                                        <form method="post"
                                              action="${pageContext.request.contextPath}/attendee/cancel-registration/${registration.id}"
                                              onsubmit="return confirm('Are you sure you want to cancel?');">

                                            <input type="hidden"
                                                   name="${_csrf.parameterName}"
                                                   value="${_csrf.token}">

                                            <button type="submit"
                                                    class="btn btn-danger btn-sm">
                                                Cancel
                                            </button>

                                        </form>

                                    </c:if>

                                </td>

                            </tr>

                        </c:forEach>

                    </tbody>

                </table>

            </div>

        </c:otherwise>

    </c:choose>

</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>
