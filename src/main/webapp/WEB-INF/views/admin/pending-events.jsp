<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pending Events - EventHub Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
</head>
<body>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/WEB-INF/views/admin/admin-sidebar.jsp">
            <jsp:param name="active" value="pending"/>
        </jsp:include>

        <div class="col-lg-10 p-4">
            <h2 class="fw-bold mb-4">Pending Event Approvals</h2>

            <c:if test="${not empty successMessage}">
                <div class="alert alert-success"><c:out value="${successMessage}"/></div>
            </c:if>
            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
            </c:if>

            <div class="admin-card p-4">
                <div class="table-responsive">
                    <table class="table table-bordered table-hover align-middle">
                        <thead class="table-light">
                            <tr>
                                <th>#</th>
                                <th>Event Title</th>
                                <th>Category</th>
                                <th>Location</th>
                                <th>Event Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty events}">
                                    <tr><td colspan="6" class="text-center text-muted py-4">No pending events awaiting approval.</td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="event" items="${events}" varStatus="loop">
                                        <tr>
                                            <td>${loop.count}</td>
                                            <td class="fw-semibold"><c:out value="${event.title}"/></td>
                                            <td><c:out value="${event.category}"/></td>
                                            <td><c:out value="${event.location}"/></td>
                                            <td class="small"><c:out value="${event.eventDate}"/></td>
                                            <td>
                                                <div class="d-flex flex-wrap gap-2">
                                                    <a href="${pageContext.request.contextPath}/admin/events/${event.id}"
                                                       class="btn btn-sm btn-outline-primary">Inspect</a>
                                                    <form method="post" action="${pageContext.request.contextPath}/admin/approve-event/${event.id}" class="d-inline">
                                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                        <input type="hidden" name="redirectTo" value="/admin/pending-events">
                                                        <button type="submit" class="btn btn-success btn-sm">Approve</button>
                                                    </form>
                                                    <form method="post" action="${pageContext.request.contextPath}/admin/reject-event/${event.id}" class="d-flex gap-1">
                                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                        <input type="hidden" name="redirectTo" value="/admin/pending-events">
                                                        <input type="text" name="reason" class="form-control form-control-sm"
                                                               placeholder="Rejection reason..." required style="width:180px;">
                                                        <button type="submit" class="btn btn-danger btn-sm">Reject</button>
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
</div>

</body>
</html>
