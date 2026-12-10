<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Register Organization - EventHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/auth.css">
</head>
<body class="auth-body py-5">

<div class="container" style="max-width: 680px;">
    <div class="card shadow-sm border-0 rounded-4">
        <div class="card-body p-4 p-md-5">
            <div class="text-center mb-4">
                <span class="badge bg-primary-subtle text-primary px-3 py-2 rounded-pill mb-2">
                    For Organizations
                </span>
                <h2 class="fw-bold mb-1">Create Organization Account</h2>
                <p class="text-muted mb-0">
                    Sign up to create events, build custom landing pages, and manage registrations.
                </p>
            </div>

            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger">
                    <c:out value="${errorMessage}"/>
                </div>
            </c:if>

            <form action="${pageContext.request.contextPath}/organization/register"
                  method="post"
                  enctype="multipart/form-data">

                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">

                <div class="row g-3">
                    <div class="col-md-6">
                        <label class="form-label fw-semibold" for="organizationName">
                            Organization Name <span class="text-danger">*</span>
                        </label>
                        <input type="text" id="organizationName" name="organizationName"
                               class="form-control" maxlength="150"
                               value="<c:out value='${organizationName}'/>"
                               placeholder="e.g. TechFest Foundation" required>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold" for="fullName">
                            Contact Person Name <span class="text-danger">*</span>
                        </label>
                        <input type="text" id="fullName" name="fullName"
                               class="form-control" maxlength="150"
                               value="<c:out value='${fullName}'/>"
                               placeholder="Your full name" required>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold" for="email">
                            Organization Email <span class="text-danger">*</span>
                        </label>
                        <input type="email" id="email" name="email"
                               class="form-control" maxlength="150"
                               value="<c:out value='${email}'/>"
                               placeholder="events@organization.org" required>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold" for="phone">
                            Phone Number <span class="text-danger">*</span>
                        </label>
                        <input type="tel" id="phone" name="phone"
                               class="form-control" maxlength="20"
                               pattern="^[+0-9()\\-\\s]{7,20}$"
                               value="<c:out value='${phone}'/>"
                               placeholder="+91 98765 43210" required>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold" for="password">
                            Password <span class="text-danger">*</span>
                        </label>
                        <input type="password" id="password" name="password"
                               class="form-control" minlength="8" maxlength="72"
                               placeholder="Minimum 8 characters" required>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold" for="logoFile">
                            Organization Logo (PNG/JPG)
                        </label>
                        <input type="file" id="logoFile" name="logoFile"
                               class="form-control" accept="image/png,image/jpeg,image/webp,image/gif">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold" for="website">Website</label>
                        <input type="url" id="website" name="website"
                               class="form-control"
                               value="<c:out value='${website}'/>"
                               placeholder="https://example.org">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold" for="address">Location / Address</label>
                        <input type="text" id="address" name="address"
                               class="form-control"
                               value="<c:out value='${address}'/>"
                               placeholder="City, Country">
                    </div>

                    <div class="col-12">
                        <label class="form-label fw-semibold" for="description">
                            Organization Description
                        </label>
                        <textarea id="description" name="description" rows="3"
                                  class="form-control" maxlength="2000"
                                  placeholder="Tell attendees about your organization and the events you host..."><c:out value='${description}'/></textarea>
                    </div>
                </div>

                <button type="submit" class="btn btn-primary btn-lg w-100 mt-4">
                    <i class="bi bi-building-add me-1"></i> Register Organization
                </button>
            </form>

            <div class="text-center mt-4">
                <p class="mb-2">
                    Already registered?
                    <a href="${pageContext.request.contextPath}/login" class="fw-semibold">Login</a>
                </p>
                <a href="${pageContext.request.contextPath}/" class="text-muted text-decoration-none">
                    <i class="bi bi-arrow-left"></i> Back to Home
                </a>
            </div>
        </div>
    </div>
</div>

</body>
</html>
