<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Access Denied - EventHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light d-flex align-items-center min-vh-100">
<div class="container text-center" style="max-width:520px;">
    <div class="card shadow-sm border-0 rounded-4 p-5">
        <h1 class="display-4 fw-bold text-danger">403</h1>
        <h4 class="fw-bold mb-2">Access Denied</h4>
        <p class="text-muted mb-4">You do not have permission to access this resource.</p>
        <a href="${pageContext.request.contextPath}/" class="btn btn-primary">Back to Home</a>
    </div>
</div>
</body>
</html>
