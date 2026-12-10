
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>
        <c:out value="${event.title}" /> - EventHub
    </title>

    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <!-- Custom CSS -->
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/event.css">
</head>

<body>

    <!-- Navbar -->
    <%@ include file="../common/navbar.jsp" %>

    <div class="container py-4">

        <!-- Success Message -->
        <c:if test="${not empty successMessage}">
            <div class="alert alert-success">
                <c:out value="${successMessage}" />
            </div>
        </c:if>

        <!-- Error Message -->
        <c:if test="${not empty errorMessage}">
            <div class="alert alert-danger">
                <c:out value="${errorMessage}" />
            </div>
        </c:if>

        <div class="event-details-card">

            <!-- Event Category -->
            <span class="badge bg-primary mb-3">
                <c:out value="${event.category}" />
            </span>

            <!-- Event Title -->
            <h1>
                <c:out value="${event.title}" />
            </h1>

            <hr>

            <!-- Event Description -->
            <h5>Event Description</h5>

            <p>
                <c:out value="${event.description}" />
            </p>

            <!-- Event Information -->
            <div class="row mt-4">

                <div class="col-md-6 mb-3">
                    <strong>Location</strong>
                    <p>
                        <c:out value="${event.location}" />
                    </p>
                </div>

                <div class="col-md-6 mb-3">
                    <strong>Event Date</strong>
                    <p>
                        <c:out value="${event.eventDate}" />
                    </p>
                </div>

                <div class="col-md-6 mb-3">
                    <strong>Capacity</strong>
                    <p>
                        <c:out value="${event.capacity}" /> people
                    </p>
                </div>

            </div>

            <hr>

            <!-- Register Button -->
            <c:if test="${pageContext.request.userPrincipal != null}">

                <form method="post"
                      action="${pageContext.request.contextPath}/events/${event.id}/register">

                    <!-- Spring Security CSRF Token -->
                    <input type="hidden"
                           name="${_csrf.parameterName}"
                           value="${_csrf.token}">

                    <button type="submit" class="btn btn-primary">
                        Register for Event
                    </button>

                </form>

            </c:if>

            <!-- Login Link for Guests -->
            <c:if test="${pageContext.request.userPrincipal == null}">

                <a href="${pageContext.request.contextPath}/login"
                   class="btn btn-primary">
                    Login to Register
                </a>

            </c:if>

            <!-- Back Button -->
            <a href="${pageContext.request.contextPath}/events"
               class="btn btn-outline-primary mt-2">

                Back to Events

            </a>

        </div>

    </div>

    <!-- Footer -->
    <%@ include file="../common/footer.jsp" %>

    <!-- Bootstrap JavaScript -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js">
    </script>

</body>
</html>
