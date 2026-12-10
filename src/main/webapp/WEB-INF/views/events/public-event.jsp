<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<c:set var="themePrimary" value="${not empty event.primaryColor ? event.primaryColor : '#2563eb'}"/>
<c:set var="themeAccent" value="${not empty event.accentColor ? event.accentColor : '#0f172a'}"/>
<c:set var="themeFont" value="${not empty event.fontFamily ? event.fontFamily : 'Inter, Arial, sans-serif'}"/>
<c:set var="template" value="${not empty event.landingTemplate ? event.landingTemplate : 'CLASSIC'}"/>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${event.title}"/> | EventHub</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">

    <style>
        :root {
            --ev-primary: ${themePrimary};
            --ev-accent: ${themeAccent};
            --ev-font: ${themeFont};
        }
        body {
            font-family: var(--ev-font);
            background: ${template == 'MINIMAL' ? '#ffffff' : '#f5f7fb'};
            color: #1e293b;
        }
        .btn-theme {
            background-color: var(--ev-primary);
            border-color: var(--ev-primary);
            color: #fff;
        }
        .btn-theme:hover {
            opacity: 0.92;
            color: #fff;
        }
        .badge-theme {
            background-color: var(--ev-primary);
            color: #fff;
        }
        .event-banner {
            width: 100%;
            max-height: 420px;
            object-fit: cover;
            border-radius: 16px;
        }
        .hero-gradient {
            background: linear-gradient(135deg, var(--ev-accent), var(--ev-primary));
            color: #fff;
            border-radius: 18px;
            padding: 48px 36px;
        }
        .event-logo {
            width: 64px;
            height: 64px;
            object-fit: cover;
            border-radius: 12px;
            background: #fff;
            padding: 4px;
        }
        .section-card {
            border: ${template == 'MINIMAL' ? '1px solid #e2e8f0' : 'none'};
            border-radius: 14px;
            background: #fff;
            box-shadow: ${template == 'MINIMAL' ? 'none' : '0 4px 18px rgba(0,0,0,0.05)'};
        }
        .section-text {
            white-space: pre-line;
            line-height: 1.75;
        }
    </style>
</head>
<body>

<nav class="navbar navbar-expand-lg navbar-dark" style="background-color: var(--ev-accent);">
    <div class="container">
        <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/">EventHub</a>
        <div class="ms-auto d-flex gap-2">
            <a class="btn btn-sm btn-outline-light" href="${pageContext.request.contextPath}/events">Browse Events</a>
            <c:if test="${pageContext.request.userPrincipal == null}">
                <a class="btn btn-sm btn-light" href="${pageContext.request.contextPath}/login">Login</a>
            </c:if>
        </div>
    </div>
</nav>

<div class="container py-5">

    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
    </c:if>
    <c:if test="${not empty successMessage}">
        <div class="alert alert-success"><c:out value="${successMessage}"/></div>
    </c:if>

    <!-- HERO SECTION -->
    <c:choose>
        <c:when test="${template == 'MODERN'}">
            <div class="hero-gradient mb-5 shadow-sm">
                <div class="row align-items-center g-4">
                    <div class="col-lg-7">
                        <div class="d-flex align-items-center gap-3 mb-3">
                            <c:if test="${not empty event.eventLogoUrl}">
                                <img src="${fn:startsWith(event.eventLogoUrl, 'http') ? event.eventLogoUrl : pageContext.request.contextPath.concat(event.eventLogoUrl)}"
                                     class="event-logo" alt="Event logo">
                            </c:if>
                            <span class="badge bg-light text-dark px-3 py-2">
                                <c:out value="${event.category}"/> &middot; <c:out value="${event.eventMode}"/>
                            </span>
                        </div>
                        <h1 class="display-5 fw-bold mb-3">
                            <c:out value="${not empty event.heroHeading ? event.heroHeading : event.title}"/>
                        </h1>
                        <c:if test="${not empty event.shortDescription}">
                            <p class="lead opacity-90 mb-4"><c:out value="${event.shortDescription}"/></p>
                        </c:if>
                        <a href="#register-section" class="btn btn-light btn-lg fw-semibold">
                            Reserve Free Spot (${totalRemainingSeats} seats left)
                        </a>
                    </div>
                    <div class="col-lg-5">
                        <c:if test="${not empty event.bannerImageUrl}">
                            <img src="${fn:startsWith(event.bannerImageUrl, 'http') ? event.bannerImageUrl : pageContext.request.contextPath.concat(event.bannerImageUrl)}"
                                 class="event-banner shadow" alt="Event banner">
                        </c:if>
                    </div>
                </div>
            </div>
        </c:when>

        <c:otherwise>
            <div class="mb-4">
                <c:choose>
                    <c:when test="${not empty event.bannerImageUrl}">
                        <img src="${fn:startsWith(event.bannerImageUrl, 'http') ? event.bannerImageUrl : pageContext.request.contextPath.concat(event.bannerImageUrl)}"
                             class="event-banner shadow-sm mb-4" alt="Event banner">
                    </c:when>
                    <c:otherwise>
                        <div class="hero-gradient text-center mb-4">
                            <h1 class="fw-bold mb-2">
                                <c:out value="${not empty event.heroHeading ? event.heroHeading : event.title}"/>
                            </h1>
                            <c:if test="${not empty event.shortDescription}">
                                <p class="lead mb-0"><c:out value="${event.shortDescription}"/></p>
                            </c:if>
                        </div>
                    </c:otherwise>
                </c:choose>

                <div class="section-card p-4">
                    <div class="d-flex flex-wrap align-items-center justify-content-between gap-3">
                        <div class="d-flex align-items-center gap-3">
                            <c:if test="${not empty event.eventLogoUrl}">
                                <img src="${fn:startsWith(event.eventLogoUrl, 'http') ? event.eventLogoUrl : pageContext.request.contextPath.concat(event.eventLogoUrl)}"
                                     class="event-logo border" alt="Event logo">
                            </c:if>
                            <div>
                                <span class="badge badge-theme mb-1"><c:out value="${event.category}"/></span>
                                <span class="badge bg-secondary-subtle text-dark mb-1"><c:out value="${event.eventMode}"/></span>
                                <h1 class="fw-bold mb-1">
                                    <c:out value="${not empty event.heroHeading ? event.heroHeading : event.title}"/>
                                </h1>
                                <c:if test="${not empty event.shortDescription}">
                                    <p class="text-muted mb-0"><c:out value="${event.shortDescription}"/></p>
                                </c:if>
                            </div>
                        </div>
                        <a href="#register-section" class="btn btn-theme btn-lg">
                            Register Now
                        </a>
                    </div>
                </div>
            </div>
        </c:otherwise>
    </c:choose>

    <!-- MAIN GRID -->
    <div class="row g-4">
        <!-- Left Content: Highlights, Custom Sections, Registration -->
        <div class="col-lg-8">

            <c:if test="${not empty event.highlights}">
                <div class="section-card p-4 mb-4">
                    <h4 class="fw-bold mb-3"><i class="bi bi-stars me-2" style="color:var(--ev-primary);"></i>Event Highlights</h4>
                    <div class="section-text"><c:out value="${event.highlights}"/></div>
                </div>
            </c:if>

            <c:choose>
                <c:when test="${not empty sections}">
                    <c:forEach var="sec" items="${sections}">
                        <div class="section-card p-4 mb-4">
                            <span class="badge bg-light text-secondary mb-2"><c:out value="${sec.sectionType}"/></span>
                            <h4 class="fw-bold mb-3"><c:out value="${sec.title}"/></h4>
                            <div class="section-text"><c:out value="${sec.content}"/></div>
                        </div>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <div class="section-card p-4 mb-4">
                        <h4 class="fw-bold mb-3">About This Event</h4>
                        <div class="section-text"><c:out value="${event.description}"/></div>
                    </div>
                </c:otherwise>
            </c:choose>

            <c:if test="${not empty event.organizerInformation}">
                <div class="section-card p-4 mb-4">
                    <h4 class="fw-bold mb-3">About the Organizer</h4>
                    <div class="section-text"><c:out value="${event.organizerInformation}"/></div>
                </div>
            </c:if>

            <!-- EMBEDDED PARTICIPANT REGISTRATION -->
            <div class="section-card p-4" id="register-section">
                <h3 class="fw-bold mb-1">Register for This Event</h3>
                <p class="text-muted mb-4">Free registration &middot; Remaining Seats: <strong>${totalRemainingSeats}</strong></p>

                <c:choose>
                    <c:when test="${previewMode}">
                        <div class="alert alert-info mb-0">
                            Registration form is disabled in Preview Mode. Publish the page to collect live registrations.
                        </div>
                    </c:when>
                    <c:when test="${not registrationOpen}">
                        <div class="alert alert-warning mb-0">
                            <i class="bi bi-lock-fill me-1"></i>
                            <c:out value="${closedReason}"/>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <form action="${pageContext.request.contextPath}/events/${event.id}/register-custom"
                              method="post">
                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                            <input type="hidden" name="source" value="public">

                            <jsp:include page="/WEB-INF/views/common/dynamic-fields.jsp"/>

                            <button type="submit" class="btn btn-theme btn-lg w-100 mt-2">
                                <i class="bi bi-check-circle me-1"></i> Complete Free Registration
                            </button>
                        </form>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <!-- Right Sidebar: Event Meta, Remaining Seats & Share -->
        <div class="col-lg-4">
            <div class="section-card p-4 mb-4">
                <h5 class="fw-bold mb-3">Event Information</h5>

                <div class="mb-3">
                    <small class="text-muted text-uppercase d-block">Date &amp; Time</small>
                    <strong><c:out value="${event.eventDate}"/></strong>
                    <c:if test="${not empty event.startTime}">
                        <div class="small text-muted">
                            <c:out value="${event.startTime}"/>
                            <c:if test="${not empty event.endTime}"> - <c:out value="${event.endTime}"/></c:if>
                        </div>
                    </c:if>
                </div>

                <div class="mb-3">
                    <small class="text-muted text-uppercase d-block">Mode &amp; Venue</small>
                    <span class="badge bg-info-subtle text-dark mb-1"><c:out value="${event.eventMode}"/></span>
                    <div class="fw-semibold"><c:out value="${event.location}"/></div>
                </div>

                <div class="mb-3">
                    <small class="text-muted text-uppercase d-block">Seats Remaining</small>
                    <strong class="fs-5" style="color:var(--ev-primary);">${totalRemainingSeats}</strong>
                    <span class="text-muted">/ ${event.capacity}</span>
                </div>

                <c:if test="${not empty event.contactEmail or not empty event.contactPhone}">
                    <div class="mb-3">
                        <small class="text-muted text-uppercase d-block">Contact</small>
                        <c:if test="${not empty event.contactEmail}">
                            <div><i class="bi bi-envelope me-1"></i> <c:out value="${event.contactEmail}"/></div>
                        </c:if>
                        <c:if test="${not empty event.contactPhone}">
                            <div><i class="bi bi-telephone me-1"></i> <c:out value="${event.contactPhone}"/></div>
                        </c:if>
                    </div>
                </c:if>

                <c:if test="${not empty event.organizer}">
                    <div>
                        <small class="text-muted text-uppercase d-block">Organized By</small>
                        <strong><c:out value="${event.organizer.fullName}"/></strong>
                    </div>
                </c:if>
            </div>

            <div class="section-card p-4">
                <h5 class="fw-bold mb-2">Share Event Link</h5>
                <div class="input-group mb-2">
                    <input type="text" id="eventShareUrl" class="form-control form-control-sm"
                           value="${pageContext.request.scheme}://${pageContext.request.serverName}:${pageContext.request.serverPort}${pageContext.request.contextPath}/event/${event.slug}"
                           readonly>
                    <button type="button" class="btn btn-sm btn-theme" onclick="copyEventLink()">Copy</button>
                </div>
                <p id="copyMessage" class="text-success small mb-2" style="display:none;"></p>
                <a id="whatsappShare" href="#" target="_blank" rel="noopener" class="btn btn-success btn-sm w-100">
                    <i class="bi bi-whatsapp me-1"></i> Share on WhatsApp
                </a>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/js/event-share.js"></script>
</body>
</html>
