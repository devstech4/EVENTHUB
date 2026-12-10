
<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<!DOCTYPE html>
<html lang="en">
<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>EventHub | Discover Events</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

</head>

<body>

    <%@ include file="../common/navbar.jsp" %>

    <section class="hero-section">

        <div class="container text-center">

            <h1>Discover Amazing Events</h1>

            <p>
                Find events, connect with people,
                and create unforgettable experiences.
            </p>

            <a href="${pageContext.request.contextPath}/events"
               class="btn btn-primary btn-lg mt-3">
                Explore Events
            </a>

            <a href="${pageContext.request.contextPath}/register"
               class="btn btn-outline-light btn-lg mt-3">
                Get Started
            </a>

        </div>

    </section>

    <section class="container py-5">

        <div class="text-center mb-5">
            <h2>Why Choose EventHub?</h2>
            <p class="text-muted">
                Everything you need to manage and discover events.
            </p>
        </div>

        <div class="row g-4">

            <div class="col-md-4">
                <div class="feature-card">
                    <h4>Discover Events</h4>
                    <p>
                        Explore events happening around you
                        and find something interesting.
                    </p>
                </div>
            </div>

            <div class="col-md-4">
                <div class="feature-card">
                    <h4>Easy Registration</h4>
                    <p>
                        Register for your favourite events
                        with a simple process.
                    </p>
                </div>
            </div>

            <div class="col-md-4">
                <div class="feature-card">
                    <h4>Manage Events</h4>
                    <p>
                        Organizations can create and manage
                        their events from one place.
                    </p>
                </div>
            </div>

        </div>

    </section>

    <%@ include file="../common/footer.jsp" %>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

    <script src="${pageContext.request.contextPath}/js/main.js"></script>

</body>
</html>
