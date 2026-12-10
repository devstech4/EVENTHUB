
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Manage Users - EventHub</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">
</head>

<body class="bg-light">

<div class="container py-5">

    <div class="d-flex justify-content-between align-items-center mb-4">

        <h2>Manage Users</h2>

        <a href="${pageContext.request.contextPath}/admin/dashboard"
           class="btn btn-secondary">
            Back to Dashboard
        </a>

    </div>

    <div class="card shadow-sm mb-4">
    
    <c:if test="${not empty successMessage}">
    <div class="alert alert-success">
        <c:out value="${successMessage}"/>
    </div>
</c:if>

<c:if test="${not empty errorMessage}">
    <div class="alert alert-danger">
        <c:out value="${errorMessage}"/>
    </div>
</c:if>

        <div class="card-body">

            <h5>Total Registered Users</h5>

            <h2 class="text-primary">
                <c:out value="${totalUsers}"/>
            </h2>

        </div>

    </div>

    <div class="card shadow-sm">

        <div class="card-body">

            <h4 class="mb-3">All Users</h4>

            <div class="table-responsive">

               <div class="card shadow-sm">

    <div class="card-body">

        <h4 class="mb-3">All Users</h4>

        <div class="table-responsive">

            <!-- ADD YOUR NEW TABLE CODE HERE -->

        </div>

    </div>

</div>
            </div>

        </div>

    </div>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>
