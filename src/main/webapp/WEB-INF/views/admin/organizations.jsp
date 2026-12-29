<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Organizer Management - EventHub Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
</head>
<body>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/WEB-INF/views/admin/admin-sidebar.jsp">
            <jsp:param name="active" value="organizers"/>
        </jsp:include>

        <div class="col-lg-10 p-4">
            <h2 class="fw-bold mb-1">Organizer Management</h2>
            <p class="text-muted mb-4">View all registered organizations, inspect their events, and control account access.</p>

            <c:if test="${not empty successMessage}">
                <div class="alert alert-success"><c:out value="${successMessage}"/></div>
            </c:if>
            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
            </c:if>

            <div class="admin-card p-3 mb-4">
                <form method="get" action="${pageContext.request.contextPath}/admin/organizers" class="row g-2">
                    <div class="col-md-8">
                        <input type="text" name="keyword" class="form-control" value="<c:out value='${keyword}'/>"
                               placeholder="Search by organization name, contact name, or email...">
                    </div>
                    <div class="col-md-4 d-flex gap-2">
                        <button type="submit" class="btn btn-primary w-100">Search Organizers</button>
                        <a href="${pageContext.request.contextPath}/admin/organizers" class="btn btn-outline-secondary">Reset</a>
                    </div>
                </form>
            </div>

            <div class="admin-card p-4">
                <div class="table-responsive">
                    <table class="table table-hover align-middle">
                        <thead class="table-light">
                            <tr>
                                <th>Organization</th>
                                <th>Contact</th>
                                <th>Events</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty organizers}">
                                    <tr><td colspan="5" class="text-center text-muted py-4">No organizers found.</td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="orgUser" items="${organizers}">
                                        <c:set var="org" value="${orgProfiles[orgUser.id]}"/>
                                        <tr>
                                            <td>
                                                <div class="fw-bold">
                                                    <c:out value="${not empty org ? org.organizationName : orgUser.fullName}"/>
                                                </div>
                                                <small class="text-muted"><c:out value="${orgUser.fullName}"/></small>
                                            </td>
                                            <td>
                                                <div><c:out value="${orgUser.email}"/></div>
                                                <c:if test="${not empty org and not empty org.phone}">
                                                    <small class="text-muted"><c:out value="${org.phone}"/></small>
                                                </c:if>
                                            </td>
                                            <td><span class="badge bg-info-subtle text-dark">${eventCounts[orgUser.id]} events</span></td>
                                            <td>
                                                <span class="badge ${orgUser.enabled ? 'bg-success' : 'bg-danger'}">
                                                    ${orgUser.enabled ? 'Active' : 'Inactive'}
                                                </span>
                                            </td>
                                            <td>
                                                <div class="d-flex flex-wrap gap-1">
                                                    <a href="${pageContext.request.contextPath}/admin/organizers/${orgUser.id}"
                                                       class="btn btn-sm btn-outline-primary">Profile &amp; Events</a>

                                                    <c:choose>
                                                        <c:when test="${orgUser.enabled}">
                                                            <form method="post" action="${pageContext.request.contextPath}/admin/users/${orgUser.id}/deactivate" class="d-inline">
                                                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                                <input type="hidden" name="redirectTo" value="/admin/organizers">
                                                                <button type="submit" class="btn btn-sm btn-outline-warning">Deactivate</button>
                                                            </form>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <form method="post" action="${pageContext.request.contextPath}/admin/users/${orgUser.id}/activate" class="d-inline">
                                                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                                <input type="hidden" name="redirectTo" value="/admin/organizers">
                                                                <button type="submit" class="btn btn-sm btn-outline-success">Activate</button>
                                                            </form>
                                                        </c:otherwise>
                                                    </c:choose>

                                                    <form method="post" action="${pageContext.request.contextPath}/admin/users/${orgUser.id}/delete"
                                                          class="d-inline" onsubmit="return confirm('Delete organizer and all their events?');">
                                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                        <input type="hidden" name="redirectTo" value="/admin/organizers">
                                                        <button type="submit" class="btn btn-sm btn-outline-danger">Delete</button>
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
