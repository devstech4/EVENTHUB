
<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Cancellation Result - EventHub</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">
</head>

<body class="bg-light">

<div class="container py-5">

    <div class="card shadow-sm mx-auto text-center"
         style="max-width: 500px;">

        <div class="card-body p-4">

            <c:if test="${not empty successMessage}">
                <h2 class="text-success">Cancellation Successful</h2>
                <p><c:out value="${successMessage}"/></p>
            </c:if>

            <c:if test="${not empty errorMessage}">
                <h2 class="text-danger">Cancellation Failed</h2>
                <p><c:out value="${errorMessage}"/></p>
            </c:if>

            <a href="${pageContext.request.contextPath}/"
               class="btn btn-primary mt-3">
                Back to Home
            </a>

        </div>
    </div>

</div>

</body>
</html>
