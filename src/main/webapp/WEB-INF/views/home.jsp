
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
        content="width=device-width, initial-scale=1.0">

    <title>EventHub | Discover Amazing Events</title>

    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
        rel="stylesheet">

    <!-- Custom CSS -->
    <link rel="stylesheet"
        href="${pageContext.request.contextPath}/css/style.css">

</head>

<body>

<!-- NAVBAR -->
<nav class="navbar navbar-expand-lg navbar-light bg-white sticky-top shadow-sm">

    <div class="container">

        <a class="navbar-brand fw-bold fs-3" href="${pageContext.request.contextPath}/">
            <span class="brand-icon"></span> EventHub
        </a>
        
        <a class="nav-link" href="${pageContext.request.contextPath}/login">
                <!--Login-->
            </a>

        <button class="navbar-toggler" type="button"
            data-bs-toggle="collapse"
            data-bs-target="#mainNavbar">

            <span class="navbar-toggler-icon"></span>

        </button>

        <div class="collapse navbar-collapse" id="mainNavbar">

            <ul class="navbar-nav mx-auto">

                <li class="nav-item">
                    <a class="nav-link active" href="${pageContext.request.contextPath}/">Home</a>
                </li>

                <li class="nav-item">
                    <a class="nav-link" href="${pageContext.request.contextPath}/events">Explore Events</a>
                </li>

                <li class="nav-item">
                    <a class="nav-link" href="#categories">Categories</a>
                </li>

                <li class="nav-item">
                    <a class="nav-link" href="#about">About</a>
                </li>

            </ul>

            <div class="d-flex gap-2">

                <a href="${pageContext.request.contextPath}/login"
                    class="btn btn-outline-primary">
                    Login
                </a>

                <a href="${pageContext.request.contextPath}/register"
                    class="btn btn-primary">
                    Get Started
                </a>
                
                <a href="${pageContext.request.contextPath}/organization/register"
   class="btn btn-primary">
    Register Your Organization
</a>

            </div>

        </div>

    </div>

</nav>


<!-- HERO SECTION -->
<section class="hero-section">

    <div class="container">

        <div class="row align-items-center">

            <div class="col-lg-7">

                <span class="hero-label">
                    YOUR EVENTS. YOUR COMMUNITY.
                </span>

                <h1 class="hero-title mt-3">

                    Discover Events.<br>

                    <span>Create Experiences.</span>

                </h1>

                <p class="hero-description">

                    Discover amazing events, connect with people
                    and create unforgettable experiences.

                    Your next great experience starts here.

                </p>

                <div class="d-flex gap-3 flex-wrap mt-4">

                    <a href="#events" class="btn btn-primary btn-lg">

                        Explore Events

                    </a>

                    <a href="${pageContext.request.contextPath}/organization/register"
                        class="btn btn-outline-dark btn-lg">

                        Create Your Event

                    </a>

                </div>

                <div class="hero-stats mt-5">

                    <div>
                        <h3>Easy</h3>
                        <p>Event Discovery</p>
                    </div>

                    <div>
                        <h3>Free</h3>
                        <p>Registrations</p>
                    </div>

                    <div>
                        <h3>Simple</h3>
                        <p>Event Management</p>
                    </div>

                </div>

            </div>

            <div class="col-lg-5 mt-5 mt-lg-0">

                <div class="hero-image-card">

                    <img
                        src="https://images.unsplash.com/photo-1501386761578-eac5c94b800a?w=900"
                        alt="People enjoying a live event"
                        class="img-fluid hero-image">

                    <div class="floating-card">

                        <span>Discover something new</span>

                        <h5 class="mb-0">
                            Your next event awaits!
                        </h5>

                    </div>

                </div>

            </div>

        </div>

    </div>

</section>


<!-- SEARCH SECTION -->
<section class="search-section">

    <div class="container">

        <div class="search-box">

            <div class="row g-3 align-items-center">

                <div class="col-md-5">

                    <label class="form-label fw-semibold">
                        Search Events
                    </label>

                    <input type="text"
                        class="form-control"
                        id="eventSearch"
                        placeholder="Search event name...">

                </div>

                <div class="col-md-4">

                    <label class="form-label fw-semibold">
                        Category
                    </label>

                    <select class="form-select" id="eventCategory">

                        <option value="all">All Categories</option>

                        <option value="technology">Technology</option>

                        <option value="business">Business</option>

                        <option value="education">Education</option>

                        <option value="music">Music</option>

                    </select>

                </div>

                <div class="col-md-3">

                    <label class="form-label d-none d-md-block">
                        &nbsp;
                    </label>

                    <button class="btn btn-primary w-100"
                        id="searchButton">

                        Search Events

                    </button>

                </div>

            </div>

        </div>

    </div>

</section>


<!-- CATEGORIES -->
<section class="categories-section" id="categories">

    <div class="container">

        <div class="section-heading text-center">

            <span>EXPLORE</span>

            <h2>Popular Categories</h2>

            <p>Find events that match your interests.</p>

        </div>

        <div class="row g-4 mt-3">

            <div class="col-6 col-md-3">

                <div class="category-card">

                    <div class="category-icon">💻</div>

                    <h5>Technology</h5>

                    <p>Tech events and workshops</p>

                </div>

            </div>

            <div class="col-6 col-md-3">

                <div class="category-card">

                    <div class="category-icon">💼</div>

                    <h5>Business</h5>

                    <p>Business and networking</p>

                </div>

            </div>

            <div class="col-6 col-md-3">

                <div class="category-card">

                    <div class="category-icon">🎓</div>

                    <h5>Education</h5>

                    <p>Learning and seminars</p>

                </div>

            </div>

            <div class="col-6 col-md-3">

                <div class="category-card">

                    <div class="category-icon">🎵</div>

                    <h5>Music</h5>

                    <p>Concerts and festivals</p>

                </div>

            </div>

        </div>

    </div>

</section>


<!-- FEATURED EVENTS -->
<section class="events-section" id="events">

    <div class="container">

        <div class="section-heading">

            <span>DISCOVER</span>

            <h2>Featured Events</h2>

            <p>Explore exciting experiences and opportunities.</p>

        </div>

        <div class="row g-4 mt-3" id="eventContainer">

            <c:choose>
                <c:when test="${not empty featuredEvents}">
                    <c:forEach var="ev" items="${featuredEvents}">
                        <div class="col-md-4 event-item"
                             data-name="<c:out value='${ev.title}'/>"
                             data-category="<c:out value='${fn:toLowerCase(ev.category)}'/>">
                            <div class="event-card">
                                <c:choose>
                                    <c:when test="${not empty ev.bannerImageUrl}">
                                        <img src="${fn:startsWith(ev.bannerImageUrl, 'http') ? ev.bannerImageUrl : pageContext.request.contextPath.concat(ev.bannerImageUrl)}"
                                             class="card-img-top" alt="<c:out value='${ev.title}'/>"
                                             style="height:200px;object-fit:cover;">
                                    </c:when>
                                    <c:otherwise>
                                        <img src="https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800"
                                             class="card-img-top" alt="Event image"
                                             style="height:200px;object-fit:cover;">
                                    </c:otherwise>
                                </c:choose>
                                <div class="card-body">
                                    <span class="event-category"><c:out value="${ev.category}"/></span>
                                    <h5><c:out value="${ev.title}"/></h5>
                                    <p>
                                        <c:out value="${fn:length(ev.description) > 100 ? fn:substring(ev.description, 0, 100).concat('...') : ev.description}"/>
                                    </p>
                                    <div class="event-info">
                                        <span>&#128197; <c:out value="${ev.eventDate}"/></span>
                                        <span>&#128205; <c:out value="${ev.location}"/></span>
                                    </div>
                                    <a href="${pageContext.request.contextPath}${ev.landingPagePublished and not empty ev.slug ? '/event/'.concat(ev.slug) : '/events/'.concat(ev.id)}"
                                       class="btn btn-outline-primary w-100 mt-3">
                                        View Event
                                    </a>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <div class="col-12 text-center py-4">
                        <p class="text-muted mb-3">No live events published yet. Organizations can register and launch their first event in minutes.</p>
                        <a href="${pageContext.request.contextPath}/organization/register" class="btn btn-primary">
                            Register Your Organization
                        </a>
                    </div>
                </c:otherwise>
            </c:choose>

        </div>

        <div class="text-center mt-4">
            <a href="${pageContext.request.contextPath}/events" class="btn btn-primary">
                Browse All Events
            </a>
        </div>

        <div id="noEvents" class="text-center mt-4 d-none">

            <p>No matching events found.</p>

        </div>

    </div>

</section>


<!-- ORGANIZATION CTA -->
<section class="organization-section" id="about">

    <div class="container">

        <div class="organization-box text-center">

            <span>FOR ORGANIZATIONS</span>

            <h2>Create and Manage Your Events</h2>

            <p>

                Build beautiful event pages, collect registrations
                and manage participants from one dashboard.

            </p>

            <a href="${pageContext.request.contextPath}/organization/register"
                class="btn btn-light btn-lg">

                Register Your Organization

            </a>

        </div>

    </div>

</section>


<!-- FOOTER -->
<footer class="footer">

    <div class="container">

        <div class="row g-4">

            <div class="col-md-6">

                <h3>EventHub</h3>

                <p>
                    Discover events. Create experiences.
                    Connect with communities.
                </p>

            </div>

            <div class="col-md-3">

                <h5>Explore</h5>

                <p><a href="#events">Events</a></p>

                <p><a href="#categories">Categories</a></p>

            </div>

            <div class="col-md-3">

                <h5>Organization</h5>

                <p>
                    <a href="${pageContext.request.contextPath}/organization/register">
                        Create an Event
                    </a>
                </p>

                <p>
                    <a href="${pageContext.request.contextPath}/login">
                        Login
                    </a>
                </p>

            </div>

        </div>

        <hr>

        <p class="text-center mb-0">

            © 2026 EventHub. All rights reserved.

        </p>

    </div>

</footer>


<!-- Bootstrap JavaScript -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js">
</script>

<!-- Custom JavaScript -->
<script src="${pageContext.request.contextPath}/js/app.js">
</script>

</body>
</html>
