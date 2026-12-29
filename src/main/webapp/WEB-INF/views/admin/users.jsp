<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>User Management - EventHub Admin</title>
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
                <div>
                    <h2 class="fw-bold mb-1">User Management</h2>
                    <p class="text-muted mb-0">Total Registered Users: <strong><c:out value="${totalUsers}"/></strong></p>
                </div>
            </div>

            <c:if test="${not empty successMessage}">
                <div class="alert alert-success"><c:out value="${successMessage}"/></div>
            </c:if>
            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
            </c:if>

            <!-- Search & Role Filter -->
            <div class="admin-card p-3 mb-4">
                <form method="get" action="${pageContext.request.contextPath}/admin/users" class="row g-2 align-items-end">
                    <div class="col-md-5">
                        <label class="form-label small fw-semibold">Search by Name or Email</label>
                        <input type="text" name="keyword" class="form-control" value="<c:out value='${keyword}'/>"
                               placeholder="Search name or email...">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label small fw-semibold">Filter by Role</label>
                        <select name="role" class="form-select">
                            <option value="">All Roles</option>
                            <option value="ADMIN" ${selectedRole == 'ADMIN' ? 'selected' : ''}>ADMIN</option>
                            <option value="ORGANIZER" ${selectedRole == 'ORGANIZER' ? 'selected' : ''}>ORGANIZER</option>
                            <option value="ATTENDEE" ${selectedRole == 'ATTENDEE' ? 'selected' : ''}>ATTENDEE</option>
                        </select>
                    </div>
                    <div class="col-md-3 d-flex gap-2">
                        <button type="submit" class="btn btn-primary w-100">Apply</button>
                        <a href="${pageContext.request.contextPath}/admin/users" class="btn btn-outline-secondary">Reset</a>
                    </div>
                </form>
            </div>

            <!-- Users Table -->
            <div class="admin-card p-4">
                <div class="table-responsive">
                    <table class="table table-hover align-middle">
                        <thead class="table-light">
                            <tr>
                                <th>ID</th>
                                <th>Name</th>
                                <th>Email</th>
                                <th>Role</th>
                                <th>Status</th>
                                <th>Joined</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty users}">
                                    <tr>
                                        <td colspan="7" class="text-center text-muted py-4">No users match your criteria.</td>
                                    </tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="u" items="${users}">
                                        <tr>
                                            <td>#<c:out value="${u.id}"/></td>
                                            <td class="fw-semibold"><c:out value="${u.fullName}"/></td>
                                            <td><c:out value="${u.email}"/></td>
                                            <td><span class="badge bg-secondary-subtle text-dark"><c:out value="${u.role}"/></span></td>
                                            <td>
                                                <span class="badge ${u.enabled ? 'bg-success' : 'bg-danger'}">
                                                    ${u.enabled ? 'Active' : 'Inactive'}
                                                </span>
                                            </td>
                                            <td class="small text-muted"><c:out value="${u.createdAt}"/></td>
                                            <td>
                                                <div class="d-flex flex-wrap gap-1">
                                                    <a href="${pageContext.request.contextPath}/admin/users/${u.id}"
                                                       class="btn btn-sm btn-outline-primary">Details</a>

                                                    <c:if test="${u.role != 'ADMIN'}">
                                                        <c:choose>
                                                            <c:when test="${u.enabled}">
                                                                <form method="post" action="${pageContext.request.contextPath}/admin/users/${u.id}/deactivate" class="d-inline">
                                                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                                    <button type="submit" class="btn btn-sm btn-outline-warning">Deactivate</button>
                                                                </form>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <form method="post" action="${pageContext.request.contextPath}/admin/users/${u.id}/activate" class="d-inline">
                                                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                                    <button type="submit" class="btn btn-sm btn-outline-success">Activate</button>
                                                                </form>
                                                            </c:otherwise>
                                                        </c:choose>

                                                        <form method="post" action="${pageContext.request.contextPath}/admin/users/${u.id}/delete"
                                                              class="d-inline" onsubmit="return confirm('Delete this user and all their associated data?');">
                                                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                            <button type="submit" class="btn btn-sm btn-outline-danger">Delete</button>
                                                        </form>
                                                    </c:if>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>

                <!-- Pagination -->
                <c:if test="${totalPages > 1}">
                    <nav class="mt-3">
                        <ul class="pagination mb-0">
                            <c:forEach begin="0" end="${totalPages - 1}" var="p">
                                <li class="page-item ${p == currentPage ? 'active' : ''}">
                                    <a class="page-link"
                                       href="${pageContext.request.contextPath}/admin/users?page=${p}&keyword=${keyword}&role=${selectedRole}">
                                        ${p + 1}
                                    </a>
                                </li>
                            </c:forEach>
                        </ul>
                    </nav>
                </c:if>
            </div>
        </div>
    </div>
</div>

</body>
</html>
