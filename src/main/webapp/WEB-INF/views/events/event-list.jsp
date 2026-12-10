
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Explore Events - EventHub</title>

    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
        rel="stylesheet">

    <!-- Event CSS -->
    <link rel="stylesheet"
        href="${pageContext.request.contextPath}/css/event.css">
</head>

<body>

    <!-- Navbar -->
    <jsp:include page="/WEB-INF/views/common/navbar.jsp" />

    <div class="container py-5">

        <!-- Page Heading -->
        <div class="text-center mb-5">
            <h1 class="fw-bold">Discover Amazing Events</h1>
            <p class="text-muted">
                Find and register for events that interest you.
            </p>
        </div>

        <!-- Search and Filter Section -->
        <div class="card shadow-sm border-0 mb-5">
            <div class="card-body p-4">

                <form action="${pageContext.request.contextPath}/events"
                    method="get">

                    <div class="row g-3">

                        <!-- Keyword -->
                        <div class="col-lg-4 col-md-6">
                            <label class="form-label fw-semibold">
                                Search Events
                            </label>

                            <input type="text"
                                name="keyword"
                                class="form-control"
                                placeholder="Search event title..."
                                value="${keyword}">
                        </div>

                        <!-- Category -->
                        <div class="col-lg-2 col-md-6">
                            <label class="form-label fw-semibold">
                                Category
                            </label>

                            <select name="category" class="form-select">

                                <option value="">All Categories</option>

                                <c:forEach var="cat" items="${categories}">
                                    <option value="${cat}"
                                        <c:if test="${selectedCategory eq cat}">
                                            selected
                                        </c:if>>
                                        ${cat}
                                    </option>
                                </c:forEach>

                            </select>
                        </div>

                        <!-- Location -->
                        <div class="col-lg-2 col-md-6">
                            <label class="form-label fw-semibold">
                                Location
                            </label>

                            <input type="text"
                                name="location"
                                class="form-control"
                                placeholder="Enter city"
                                value="${location}">
                        </div>

                        <!-- Sorting -->
                        <div class="col-lg-2 col-md-6">
                            <label class="form-label fw-semibold">
                                Sort By
                            </label>

                            <select name="sortBy" class="form-select">

                                <option value="earliest"
                                    <c:if test="${sortBy eq 'earliest'}">
                                        selected
                                    </c:if>>
                                    Earliest First
                                </option>

                                <option value="latest"
                                    <c:if test="${sortBy eq 'latest'}">
                                        selected
                                    </c:if>>
                                    Latest First
                                </option>

                            </select>
                        </div>

                        <!-- Buttons -->
                        <div class="col-lg-2 col-md-12 d-flex align-items-end gap-2">

                            <button type="submit"
                                class="btn btn-primary w-100">
                                Search
                            </button>

                            <a href="${pageContext.request.contextPath}/events"
                                class="btn btn-outline-secondary">
                                Clear
                            </a>

                        </div>

                    </div>

                </form>

            </div>
        </div>

        <!-- Event List Heading -->
        <div class="d-flex justify-content-between align-items-center mb-4">

            <h3 class="fw-bold mb-0">Available Events</h3>

            <span class="text-muted">
                <c:out value="${events.size()}" /> events found
            </span>

        </div>

        <!-- Events -->
        <div class="row g-4">

            <c:choose>

                <c:when test="${not empty events}">

                    <c:forEach var="event" items="${events}">

                        <div class="col-lg-4 col-md-6">

                            <div class="card event-card shadow-sm h-100 border-0">

                                <div class="card-body p-4">

                                    <span class="badge bg-primary mb-3">
                                        <c:out value="${event.category}" />
                                    </span>

                                    <h5 class="fw-bold">
                                        <c:out value="${event.title}" />
                                    </h5>

                                    <p class="text-muted">
                                        <c:choose>
                                            <c:when test="${event.description.length() > 120}">
                                                <c:out value="${event.description.substring(0,120)}" />...
                                            </c:when>
                                            <c:otherwise>
                                                <c:out value="${event.description}" />
                                            </c:otherwise>
                                        </c:choose>
                                    </p>

                                    <p class="mb-2">
                                        <strong>Location:</strong>
                                        <c:out value="${event.location}" />
                                    </p>

                                    <p class="mb-2">
                                        <strong>Date:</strong>
                                        <c:out value="${event.eventDate}" />
                                    </p>

                                    <p class="mb-3">
                                        <strong>Capacity:</strong>
                                        <c:out value="${event.capacity}" />
                                    </p>

                                    <a href="${pageContext.request.contextPath}/events/${event.id}"
                                        class="btn btn-outline-primary w-100">
                                        View Details
                                    </a>

                                </div>

                            </div>

                        </div>

                    </c:forEach>

                </c:when>

                <c:otherwise>

                    <div class="col-12 text-center py-5">

                        <h4 class="text-muted">
                            No Events Found
                        </h4>

                        <p class="text-muted">
                            Try changing your search or filters.
                        </p>

                        <a href="${pageContext.request.contextPath}/events"
                            class="btn btn-primary">
                            View All Events
                        </a>

                    </div>

                </c:otherwise>

            </c:choose>

        </div>

    </div>

    <!-- Footer -->
    <jsp:include page="/WEB-INF/views/common/footer.jsp" />

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js">
    </script>

</body>
</html>
