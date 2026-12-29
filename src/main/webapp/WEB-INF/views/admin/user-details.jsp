<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>User Details - EventHub Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
</head>
<body>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/WEB-INF/views/admin/admin-sidebar.jsp">
            <jsp:param name="active" value="users"/>
        </jsp:include>

        <div class="col-lg-10 p-4">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h2 class="fw-bold mb-0">User Details</h2>
                <a href="${pageContext.request.contextPath}/admin/users" class="btn btn-outline-secondary">Back to Users</a>
            </div>

            <div class="admin-card p-4 mb-4">
                <div class="row g-3">
                    <div class="col-md-4"><small class="text-muted d-block">Full Name</small><strong><c:out value="${user.fullName}"/></strong></div>
                    <div class="col-md-4"><small class="text-muted d-block">Email</small><strong><c:out value="${user.email}"/></strong></div>
                    <div class="col-md-2"><small class="text-muted d-block">Role</small><span class="badge bg-primary"><c:out value="${user.role}"/></span></div>
                    <div class="col-md-2"><small class="text-muted d-block">Status</small><span class="badge ${user.enabled ? 'bg-success' : 'bg-danger'}">${user.enabled ? 'Active' : 'Inactive'}</span></div>
                    <div class="col-md-4"><small class="text-muted d-block">Created At</small><span><c:out value="${user.createdAt}"/></span></div>
                </div>
            </div>

            <c:if test="${not empty organization}">
                <div class="admin-card p-4 mb-4">
                    <h5 class="fw-bold mb-3">Organization Profile</h5>
                    <p class="mb-1"><strong>Name:</strong> <c:out value="${organization.organizationName}"/></p>
                    <p class="mb-1"><strong>Phone:</strong> <c:out value="${organization.phone}"/></p>
                    <p class="mb-1"><strong>Website:</strong> <c:out value="${organization.website}"/></p>
                    <p class="mb-0"><strong>Description:</strong> <c:out value="${organization.description}"/></p>
                </div>
            </c:if>

            <c:if test="${not empty createdEvents}">
                <div class="admin-card p-4 mb-4">
                    <h5 class="fw-bold mb-3">Created Events (${createdEvents.size()})</h5>
                    <ul class="list-group list-group-flush">
                        <c:forEach var="e" items="${createdEvents}">
                            <li class="list-group-item px-0 d-flex justify-content-between">
                                <span><c:out value="${e.title}"/> (<c:out value="${e.status}"/>)</span>
                                <a href="${pageContext.request.contextPath}/admin/events/${e.id}" class="btn btn-sm btn-outline-primary">View Event</a>
                            </li>
                        </c:forEach>
                    </ul>
                </div>
            </c:if>

            <c:if test="${not empty registrations}">
                <div class="admin-card p-4">
                    <h5 class="fw-bold mb-3">Event Registrations (${registrations.size()})</h5>
                    <ul class="list-group list-group-flush">
                        <c:forEach var="r" items="${registrations}">
                            <li class="list-group-item px-0 d-flex justify-content-between">
                                <span><c:out value="${r.event.title}"/> &mdash; <c:out value="${r.status}"/></span>
                                <a href="${pageContext.request.contextPath}/admin/registrations/${r.id}" class="btn btn-sm btn-outline-primary">Booking</a>
                            </li>
                        </c:forEach>
                    </ul>
                </div>
            </c:if>
        </div>
    </div>
</div>

</body>
</html>
