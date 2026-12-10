
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Login - EventHub</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/auth.css">
</head>

<body class="auth-body">

    <div class="auth-container">

        <div class="auth-card">

            <h2 class="text-center fw-bold">Welcome Back</h2>

            <p class="text-center text-muted">
                Login to your EventHub account
            </p>

            <!-- Registration success message -->
            <c:if test="${not empty successMessage}">
                <div class="alert alert-success">
                    <c:out value="${successMessage}"/>
                </div>
            </c:if>

            <!-- Login error message -->
            <c:if test="${param.error != null}">
                <div class="alert alert-danger">
                    Invalid email or password.
                </div>
            </c:if>

            <!-- Logout success message -->
            <c:if test="${param.logout != null}">
                <div class="alert alert-success">
                    You have logged out successfully.
                </div>
            </c:if>

            <!-- Login form -->
            <form action="${pageContext.request.contextPath}/login"
                  method="post">

                <!-- CSRF Token -->
                <input type="hidden"
                       name="${_csrf.parameterName}"
                       value="${_csrf.token}">

                <div class="mb-3">

                    <label class="form-label">
                        Email Address
                    </label>

                    <input type="email"
                           name="email"
                           class="form-control"
                           placeholder="Enter your email"
                           autocomplete="username"
                           required>

                </div>

                <div class="mb-3">

                    <label class="form-label">
                        Password
                    </label>

                    <input type="password"
                           name="password"
                           class="form-control"
                           placeholder="Enter your password"
                           autocomplete="current-password"
                           required>

                </div>

                <button type="submit"
                        class="btn btn-primary w-100">

                    Login

                </button>

            </form>

            <p class="text-center mt-4 mb-0">

                Don't have an account?

                <a href="${pageContext.request.contextPath}/register">
                    Register
                </a>

            </p>

            <p class="text-center mt-3">

                <a href="${pageContext.request.contextPath}/">
                    Back to Home
                </a>

            </p>

        </div>

    </div>

</body>
</html>
