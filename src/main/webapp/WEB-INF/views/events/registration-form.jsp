<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${event.title}"/> - Registration</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/event.css">
</head>
<body class="bg-light">

<div class="container py-5" style="max-width: 780px;">
    <div class="card shadow-sm border-0 rounded-4 mb-4">
        <div class="card-body p-4">
            <span class="badge bg-primary mb-2"><c:out value="${event.category}"/></span>
            <h2 class="fw-bold mb-1"><c:out value="${event.title}"/></h2>
            <p class="text-muted mb-0">
                <c:out value="${event.location}"/> &middot; <c:out value="${event.eventDate}"/>
            </p>
        </div>
    </div>

    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
    </c:if>

    <div class="card shadow-sm border-0 rounded-4">
        <div class="card-body p-4 p-md-5">
            <h4 class="fw-bold mb-3">Participant Registration</h4>

            <form action="${pageContext.request.contextPath}/events/${event.id}/register-custom" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">

                <jsp:include page="/WEB-INF/views/common/dynamic-fields.jsp"/>

                <div class="d-grid gap-2 mt-4">
                    <button type="submit" class="btn btn-primary btn-lg">Complete Registration</button>
                    <a href="${pageContext.request.contextPath}/events/${event.id}" class="btn btn-outline-secondary">
                        Back to Event
                    </a>
                </div>
            </form>
        </div>
    </div>
</div>

</body>
</html>
