
<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <title>Attendee Dashboard - EventHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">
</head>
<body class="bg-light">

<div class="container py-5">
    <div class="card shadow p-4">
        <h2>Attendee Dashboard</h2>
        <p>Welcome to EventHub! Discover and register for events.</p>
       
       
       <!-- EXPLORE EVENTS -->
<a href="${pageContext.request.contextPath}/events"
   class="btn btn-primary">
    Explore Events
</a>

<!-- MY REGISTRATIONS -->
<a href="${pageContext.request.contextPath}/attendee/my-registrations"
   class="btn btn-success">
    My Registrations
</a>
       
        <form action="${pageContext.request.contextPath}/logout"
              method="post" class="mt-3">
            <input type="hidden" name="${_csrf.parameterName}"
                   value="${_csrf.token}">
            <button class="btn btn-outline-danger">Logout</button>
        </form>
    </div>
</div>

</body>
</html>
