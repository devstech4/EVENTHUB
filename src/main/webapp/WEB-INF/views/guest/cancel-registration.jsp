
<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Cancel Registration - EventHub</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">
</head>

<body class="bg-light">

<div class="container py-5">

    <div class="card shadow-sm mx-auto" style="max-width: 550px;">

        <div class="card-body p-4 text-center">

            <h2 class="mb-3">Cancel Registration?</h2>

            <p class="text-muted">
                Are you sure you want to cancel your registration?
            </p>

            <h5>${registration.event.title}</h5>

            <p>
                <strong>Name:</strong>
                <c:out value="${registration.attendeeName}"/>
            </p>

            <p>
                <strong>Email:</strong>
                <c:out value="${registration.attendeeEmail}"/>
            </p>

            <form method="post"
                  action="${pageContext.request.contextPath}/guest/cancel-registration/${registration.id}">

                <input type="hidden"
                       name="${_csrf.parameterName}"
                       value="${_csrf.token}">

                <input type="hidden"
                       name="token"
                       value="${token}">

                <button type="submit" class="btn btn-danger">
                    Confirm Cancellation
                </button>

                <a href="${pageContext.request.contextPath}/"
                   class="btn btn-secondary">
                    Go Back
                </a>

            </form>

        </div>
    </div>

</div>

</body>
</html>
