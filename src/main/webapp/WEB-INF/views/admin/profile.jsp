<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Profile - EventHub Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
</head>
<body>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/WEB-INF/views/admin/admin-sidebar.jsp">
            <jsp:param name="active" value="profile"/>
        </jsp:include>

        <div class="col-lg-10 p-4">
            <h2 class="fw-bold mb-1">Admin Profile &amp; Security</h2>
            <p class="text-muted mb-4">Manage your administrator account details and password.</p>

            <c:if test="${not empty successMessage}">
                <div class="alert alert-success"><c:out value="${successMessage}"/></div>
            </c:if>
            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
            </c:if>

            <div class="row g-4">
                <div class="col-lg-6">
                    <div class="admin-card p-4 mb-4">
                        <h5 class="fw-bold mb-3">Update Name &amp; Email</h5>
                        <form method="post" action="${pageContext.request.contextPath}/admin/profile/update">
                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">

                            <div class="mb-3">
                                <label class="form-label fw-semibold">Full Name *</label>
                                <input type="text" name="fullName" class="form-control"
                                       value="<c:out value='${admin.fullName}'/>" required>
                            </div>

                            <div class="mb-3">
                                <label class="form-label fw-semibold">Email Address *</label>
                                <input type="email" name="email" class="form-control"
                                       value="<c:out value='${admin.email}'/>" required>
                            </div>

                            <button type="submit" class="btn btn-primary">Save Profile</button>
                        </form>
                    </div>

                    <div class="admin-card p-4">
                        <h5 class="fw-bold mb-3">Account Information</h5>
                        <p class="mb-1"><strong>User ID:</strong> #<c:out value="${admin.id}"/></p>
                        <p class="mb-1"><strong>Role:</strong> <span class="badge bg-dark"><c:out value="${admin.role}"/></span></p>
                        <p class="mb-1"><strong>Account Status:</strong> <span class="badge bg-success">${admin.enabled ? 'Active' : 'Disabled'}</span></p>
                        <p class="mb-3"><strong>Created At:</strong> <c:out value="${admin.createdAt}"/></p>

                        <form action="${pageContext.request.contextPath}/logout" method="post">
                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                            <button type="submit" class="btn btn-outline-danger">
                                <i class="bi bi-box-arrow-right me-1"></i> Secure Logout
                            </button>
                        </form>
                    </div>
                </div>

                <div class="col-lg-6">
                    <div class="admin-card p-4">
                        <h5 class="fw-bold mb-3">Change Password</h5>
                        <form method="post" action="${pageContext.request.contextPath}/admin/profile/password">
                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">

                            <div class="mb-3">
                                <label class="form-label fw-semibold">Current Password *</label>
                                <input type="password" name="currentPassword" class="form-control" required>
                            </div>

                            <div class="mb-3">
                                <label class="form-label fw-semibold">New Password (min 8 chars) *</label>
                                <input type="password" name="newPassword" class="form-control" minlength="8" required>
                            </div>

                            <div class="mb-3">
                                <label class="form-label fw-semibold">Confirm New Password *</label>
                                <input type="password" name="confirmPassword" class="form-control" minlength="8" required>
                            </div>

                            <button type="submit" class="btn btn-warning fw-semibold">Update Password</button>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

</body>
</html>
