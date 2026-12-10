
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Register - EventHub</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/auth.css">
</head>

<body class="auth-body">

    <div class="auth-container">

        <div class="auth-card">

            <h2 class="text-center fw-bold">Create Account</h2>

            <p class="text-center text-muted">
                Join the EventHub community
            </p>

            <!-- Registration error message -->
            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger">
                    <c:out value="${errorMessage}"/>
                </div>
            </c:if>

            <!-- Spring validation errors -->
            <c:set var="bindingResult"
                   value="${requestScope['org.springframework.validation.BindingResult.registerRequest']}"/>

            <c:if test="${not empty bindingResult.fieldErrors}">
                <div class="alert alert-danger">
                    <strong>Please correct these errors:</strong>

                    <ul class="mb-0 mt-2">
                        <c:forEach var="fieldError"
                                   items="${bindingResult.fieldErrors}">
                            <li>
                                <c:out value="${fieldError.defaultMessage}"/>
                            </li>
                        </c:forEach>

                        <c:forEach var="globalError"
                                   items="${bindingResult.globalErrors}">
                            <li>
                                <c:out value="${globalError.defaultMessage}"/>
                            </li>
                        </c:forEach>
                    </ul>
                </div>
            </c:if>

            <!-- Registration form -->
            <form action="${pageContext.request.contextPath}/register"
                  method="post"
                  id="registerForm">

                <!-- CSRF Token -->
                <input type="hidden"
                       name="${_csrf.parameterName}"
                       value="${_csrf.token}">

                <!-- Full Name -->
                <div class="mb-3">

                    <label class="form-label" for="fullName">
                        Full Name
                    </label>

                    <input type="text"
                           id="fullName"
                           name="fullName"
                           class="form-control"
                           placeholder="Enter your full name"
                           value="<c:out value='${registerRequest.fullName}'/>"
                           maxlength="150"
                           autocomplete="name"
                           required>

                </div>

                <!-- Email -->
                <div class="mb-3">

                    <label class="form-label" for="email">
                        Email Address
                    </label>

                    <input type="email"
                           id="email"
                           name="email"
                           class="form-control"
                           placeholder="Enter your email"
                           value="<c:out value='${registerRequest.email}'/>"
                           maxlength="150"
                           autocomplete="email"
                           required>

                </div>

                <!-- Password -->
                <div class="mb-3">

                    <label class="form-label" for="password">
                        Password
                    </label>

                    <input type="password"
                           id="password"
                           name="password"
                           class="form-control"
                           placeholder="Minimum 8 characters"
                           minlength="8"
                           maxlength="72"
                           autocomplete="new-password"
                           required>

                    <small class="text-muted">
                        Password must contain at least 8 characters.
                    </small>

                </div>

                <!-- Account Type -->
                <div class="mb-3">

                    <label class="form-label" for="role">
                        Account Type
                    </label>

                    <select id="role"
                            name="role"
                            class="form-select"
                            required>

                        <option value="">Select account type</option>

                        <option value="ATTENDEE"
                            ${registerRequest.role == 'ATTENDEE' ? 'selected' : ''}>
                            Attendee
                        </option>

                        <option value="ORGANIZER"
                            ${registerRequest.role == 'ORGANIZER' ? 'selected' : ''}>
                            Organizer
                        </option>

                    </select>

                </div>

                <!-- Submit -->
                <button type="submit"
                        class="btn btn-primary w-100">

                    Create Account

                </button>

            </form>

            <p class="text-center mt-4">

                Already have an account?

                <a href="${pageContext.request.contextPath}/login">
                    Login
                </a>

            </p>

            <p class="text-center">

                <a href="${pageContext.request.contextPath}/">
                    Back to Home
                </a>

            </p>

        </div>

    </div>

    <script src="${pageContext.request.contextPath}/js/validation.js"></script>

</body>
</html>
