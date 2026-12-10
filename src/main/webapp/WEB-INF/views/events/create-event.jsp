<%@ page language="java" contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Create Event - EventHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/event.css">
</head>
<body class="bg-light">

<%@ include file="../common/navbar.jsp" %>

<div class="container py-5" style="max-width: 860px;">
    <div class="card shadow-sm border-0 rounded-4">
        <div class="card-body p-4 p-md-5">
            <h2 class="fw-bold mb-1">Create New Event</h2>
            <p class="text-muted mb-4">Step 1: Enter event details &amp; media. Next, customize the landing page, form, and ticket categories.</p>

            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
            </c:if>

            <form action="${pageContext.request.contextPath}/organization/create-event"
                  method="post" enctype="multipart/form-data">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">

                <div class="row g-3">
                    <div class="col-md-8">
                        <label class="form-label fw-semibold">Event Title *</label>
                        <input type="text" name="title" class="form-control"
                               value="<c:out value='${eventRequest.title}'/>" required>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label fw-semibold">Category *</label>
                        <select name="category" class="form-select" required>
                            <option value="">Select category</option>
                            <option value="Technology" ${eventRequest.category == 'Technology' ? 'selected' : ''}>Technology</option>
                            <option value="Education" ${eventRequest.category == 'Education' ? 'selected' : ''}>Education</option>
                            <option value="Music" ${eventRequest.category == 'Music' ? 'selected' : ''}>Music</option>
                            <option value="Business" ${eventRequest.category == 'Business' ? 'selected' : ''}>Business</option>
                            <option value="Sports" ${eventRequest.category == 'Sports' ? 'selected' : ''}>Sports</option>
                            <option value="Other" ${eventRequest.category == 'Other' ? 'selected' : ''}>Other</option>
                        </select>
                    </div>

                    <div class="col-12">
                        <label class="form-label fw-semibold">Description *</label>
                        <textarea name="description" class="form-control" rows="4" required><c:out value="${eventRequest.description}"/></textarea>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label fw-semibold">Event Date &amp; Time *</label>
                        <input type="datetime-local" name="eventDate" class="form-control"
                               value="${eventRequest.eventDate}" required>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label fw-semibold">Start Time</label>
                        <input type="time" name="startTime" class="form-control" value="${eventRequest.startTime}">
                    </div>

                    <div class="col-md-4">
                        <label class="form-label fw-semibold">End Time</label>
                        <input type="time" name="endTime" class="form-control" value="${eventRequest.endTime}">
                    </div>

                    <div class="col-md-4">
                        <label class="form-label fw-semibold">Event Mode *</label>
                        <select name="eventMode" class="form-select">
                            <option value="OFFLINE" ${eventRequest.eventMode == 'OFFLINE' ? 'selected' : ''}>Offline (In-Person)</option>
                            <option value="ONLINE" ${eventRequest.eventMode == 'ONLINE' ? 'selected' : ''}>Online (Virtual)</option>
                            <option value="HYBRID" ${eventRequest.eventMode == 'HYBRID' ? 'selected' : ''}>Hybrid</option>
                        </select>
                    </div>

                    <div class="col-md-5">
                        <label class="form-label fw-semibold">Venue / Meeting Link *</label>
                        <input type="text" name="location" class="form-control"
                               value="<c:out value='${eventRequest.location}'/>"
                               placeholder="Hall name, City or Zoom/Meet URL" required>
                    </div>

                    <div class="col-md-3">
                        <label class="form-label fw-semibold">Max Capacity *</label>
                        <input type="number" name="capacity" class="form-control" min="1"
                               value="${eventRequest.capacity}" required>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold">Registration Opens</label>
                        <input type="datetime-local" name="registrationStartDate" class="form-control"
                               value="${eventRequest.registrationStartDate}">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold">Registration Closes</label>
                        <input type="datetime-local" name="registrationEndDate" class="form-control"
                               value="${eventRequest.registrationEndDate}">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold">Contact Email</label>
                        <input type="email" name="contactEmail" class="form-control"
                               value="<c:out value='${eventRequest.contactEmail}'/>"
                               placeholder="support@event.org">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold">Contact Phone</label>
                        <input type="tel" name="contactPhone" class="form-control"
                               value="<c:out value='${eventRequest.contactPhone}'/>"
                               placeholder="+91 98765 43210">
                    </div>

                    <div class="col-12">
                        <label class="form-label fw-semibold">Organizer Details</label>
                        <textarea name="organizerInformation" class="form-control" rows="2"
                                  placeholder="About the organizing team or hosts"><c:out value="${eventRequest.organizerInformation}"/></textarea>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold">Upload Event Banner</label>
                        <input type="file" name="bannerFile" class="form-control" accept="image/*">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold">Upload Event Logo</label>
                        <input type="file" name="logoFile" class="form-control" accept="image/*">
                    </div>
                </div>

                <div class="mt-4 d-flex gap-2">
                    <button type="submit" class="btn btn-primary btn-lg">Create Event</button>
                    <a href="${pageContext.request.contextPath}/organization/manage-events"
                       class="btn btn-outline-secondary btn-lg">Cancel</a>
                </div>
            </form>
        </div>
    </div>
</div>

</body>
</html>
