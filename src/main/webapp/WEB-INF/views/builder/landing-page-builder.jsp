<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Landing Page Builder - EventHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        .section-item[draggable="true"] { cursor: grab; }
        .section-item.dragging { opacity: 0.55; border: 2px dashed #2563eb !important; }
    </style>
</head>
<body class="bg-light">

<div class="container py-4">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
            <h2 class="fw-bold mb-1">No-Code Landing Page Builder</h2>
            <p class="text-muted mb-0">
                Event: <strong><c:out value="${event.title}"/></strong>
                <c:if test="${not empty event.slug}">
                    &middot; Public Link:
                    <a href="${pageContext.request.contextPath}/event/${event.slug}" target="_blank">
                        /event/<c:out value="${event.slug}"/>
                    </a>
                </c:if>
            </p>
        </div>

        <div class="d-flex flex-wrap gap-2">
            <a href="${pageContext.request.contextPath}/organization/events/${event.id}/landing-page/preview"
               target="_blank" class="btn btn-outline-dark">
                <i class="bi bi-eye me-1"></i> Preview Page
            </a>
            <a href="${pageContext.request.contextPath}/organization/events/${event.id}/form-builder"
               class="btn btn-outline-primary">Form Builder</a>
            <a href="${pageContext.request.contextPath}/organization/events/${event.id}/tickets"
               class="btn btn-outline-primary">Tickets &amp; Capacity</a>
            <a href="${pageContext.request.contextPath}/organization/manage-events"
               class="btn btn-secondary">Back to Events</a>
        </div>
    </div>

    <c:if test="${not empty successMessage}">
        <div class="alert alert-success"><c:out value="${successMessage}"/></div>
    </c:if>
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
    </c:if>

    <div class="row g-4">
        <!-- Left Column: Theme, Hero, Media & Publishing -->
        <div class="col-lg-5">
            <div class="card shadow-sm border-0 rounded-3 mb-4">
                <div class="card-header bg-dark text-white">
                    <h5 class="mb-0"><i class="bi bi-palette me-2"></i>Design, Headings &amp; Publishing</h5>
                </div>
                <div class="card-body">
                    <form method="post"
                          action="${pageContext.request.contextPath}/organization/events/${event.id}/landing-page"
                          enctype="multipart/form-data">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Page Template</label>
                            <select name="landingTemplate" class="form-select">
                                <option value="CLASSIC" ${landingPage.landingTemplate == 'CLASSIC' ? 'selected' : ''}>Classic Banner &amp; Cards</option>
                                <option value="MODERN" ${landingPage.landingTemplate == 'MODERN' ? 'selected' : ''}>Modern Gradient Split</option>
                                <option value="MINIMAL" ${landingPage.landingTemplate == 'MINIMAL' ? 'selected' : ''}>Minimal Editorial</option>
                            </select>
                        </div>

                        <div class="row g-2 mb-3">
                            <div class="col-4">
                                <label class="form-label fw-semibold">Primary Color</label>
                                <input type="color" name="primaryColor" class="form-control form-control-color w-100"
                                       value="${landingPage.primaryColor}">
                            </div>
                            <div class="col-4">
                                <label class="form-label fw-semibold">Accent Color</label>
                                <input type="color" name="accentColor" class="form-control form-control-color w-100"
                                       value="${landingPage.accentColor}">
                            </div>
                            <div class="col-4">
                                <label class="form-label fw-semibold">Font</label>
                                <select name="fontFamily" class="form-select">
                                    <option value="Inter, Arial, sans-serif" ${landingPage.fontFamily.startsWith('Inter') ? 'selected' : ''}>Sans (Inter)</option>
                                    <option value="Georgia, serif" ${landingPage.fontFamily.startsWith('Georgia') ? 'selected' : ''}>Serif (Georgia)</option>
                                    <option value="'Poppins', sans-serif" ${landingPage.fontFamily.contains('Poppins') ? 'selected' : ''}>Modern (Poppins)</option>
                                </select>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Hero Heading</label>
                            <input type="text" name="heroHeading" class="form-control" maxlength="200"
                                   value="<c:out value='${landingPage.heroHeading}'/>"
                                   placeholder="Main headline shown on event page">
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Short Description / Tagline</label>
                            <textarea name="shortDescription" class="form-control" rows="2" maxlength="1000"><c:out value="${landingPage.shortDescription}"/></textarea>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Event Highlights (one per line)</label>
                            <textarea name="highlights" class="form-control" rows="3" maxlength="2000"
                                      placeholder="Keynote speakers&#10;Free certificate&#10;Hands-on workshops"><c:out value="${landingPage.highlights}"/></textarea>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Organizer Bio / Details</label>
                            <textarea name="organizerInformation" class="form-control" rows="2" maxlength="1000"><c:out value="${landingPage.organizerInformation}"/></textarea>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Upload Custom Banner Image</label>
                            <input type="file" name="bannerFile" class="form-control mb-2" accept="image/*">
                            <input type="text" name="bannerImageUrl" class="form-control form-control-sm"
                                   value="<c:out value='${landingPage.bannerImageUrl}'/>"
                                   placeholder="Or paste an image URL">
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Upload Event Logo</label>
                            <input type="file" name="logoFile" class="form-control mb-2" accept="image/*">
                            <input type="hidden" name="eventLogoUrl" value="<c:out value='${landingPage.eventLogoUrl}'/>">
                        </div>

                        <div class="form-check form-switch mb-3">
                            <input class="form-check-input" type="checkbox" id="landingPagePublished"
                                   name="landingPagePublished" value="true"
                                   ${landingPage.landingPagePublished ? 'checked' : ''}>
                            <label class="form-check-label fw-semibold" for="landingPagePublished">
                                Publish Public Landing Page
                            </label>
                        </div>

                        <button type="submit" class="btn btn-primary w-100">
                            <i class="bi bi-save me-1"></i> Save Appearance &amp; Settings
                        </button>
                    </form>
                </div>
            </div>

            <!-- Add Section Form -->
            <div class="card shadow-sm border-0 rounded-3">
                <div class="card-header bg-primary text-white">
                    <h5 class="mb-0"><i class="bi bi-layout-text-window-reverse me-2"></i>Add Content Section</h5>
                </div>
                <div class="card-body">
                    <form method="post"
                          action="${pageContext.request.contextPath}/organization/events/${event.id}/landing-page/sections/add">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Section Type *</label>
                            <select name="sectionType" class="form-select" required>
                                <option value="ABOUT">About the Event</option>
                                <option value="SCHEDULE">Event Schedule</option>
                                <option value="SPEAKERS">Speakers / Guests</option>
                                <option value="SPONSORS">Sponsors</option>
                                <option value="VENUE">Venue Details</option>
                                <option value="FAQS">FAQs</option>
                                <option value="CONTACT">Contact Information</option>
                            </select>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Section Heading *</label>
                            <input type="text" name="title" class="form-control" maxlength="150"
                                   placeholder="e.g. Event Schedule" required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Section Content *</label>
                            <textarea name="content" class="form-control" rows="4" maxlength="4000"
                                      placeholder="Enter schedule items, speaker bios, FAQs, etc." required></textarea>
                        </div>

                        <button type="submit" class="btn btn-primary w-100">
                            <i class="bi bi-plus-circle me-1"></i> Add Section
                        </button>
                    </form>
                </div>
            </div>
        </div>

        <!-- Right Column: Reorderable Sections -->
        <div class="col-lg-7">
            <div class="card shadow-sm border-0 rounded-3">
                <div class="card-header bg-white border-bottom d-flex justify-content-between align-items-center py-3">
                    <div>
                        <h5 class="mb-0 fw-bold">Page Sections (Drag &amp; Drop or Up/Down)</h5>
                        <small class="text-muted">Reorder sections to control how they appear on the public page.</small>
                    </div>
                    <form id="reorderForm" method="post"
                          action="${pageContext.request.contextPath}/organization/events/${event.id}/landing-page/sections/reorder">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                        <input type="hidden" id="sectionOrderInput" name="sectionOrder" value="">
                        <button type="submit" id="saveOrderBtn" class="btn btn-sm btn-outline-success d-none">
                            <i class="bi bi-check2"></i> Save Drag Order
                        </button>
                    </form>
                </div>
                <div class="card-body" id="sectionsContainer">
                    <c:choose>
                        <c:when test="${not empty sections}">
                            <c:forEach var="section" items="${sections}" varStatus="loop">
                                <div class="border rounded-3 p-3 mb-3 bg-white section-item"
                                     draggable="true" data-id="${section.id}">
                                    <div class="d-flex justify-content-between align-items-center mb-2">
                                        <div class="d-flex align-items-center gap-2">
                                            <i class="bi bi-grip-vertical text-muted"></i>
                                            <span class="badge bg-secondary"><c:out value="${section.sectionType}"/></span>
                                            <span class="badge ${section.visible ? 'bg-success' : 'bg-warning text-dark'}">
                                                ${section.visible ? 'Visible' : 'Hidden'}
                                            </span>
                                        </div>

                                        <div class="d-flex gap-1">
                                            <form method="post"
                                                  action="${pageContext.request.contextPath}/organization/events/${event.id}/landing-page/sections/${section.id}/move"
                                                  class="d-inline">
                                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                <input type="hidden" name="direction" value="up">
                                                <button type="submit" class="btn btn-sm btn-outline-secondary"
                                                        ${loop.first ? 'disabled' : ''} title="Move Up">
                                                    <i class="bi bi-arrow-up"></i>
                                                </button>
                                            </form>
                                            <form method="post"
                                                  action="${pageContext.request.contextPath}/organization/events/${event.id}/landing-page/sections/${section.id}/move"
                                                  class="d-inline">
                                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                <input type="hidden" name="direction" value="down">
                                                <button type="submit" class="btn btn-sm btn-outline-secondary"
                                                        ${loop.last ? 'disabled' : ''} title="Move Down">
                                                    <i class="bi bi-arrow-down"></i>
                                                </button>
                                            </form>
                                        </div>
                                    </div>

                                    <form method="post"
                                          action="${pageContext.request.contextPath}/organization/events/${event.id}/landing-page/sections/${section.id}/update">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                        <input type="hidden" name="sectionType" value="<c:out value='${section.sectionType}'/>">

                                        <div class="mb-2">
                                            <input type="text" name="title" class="form-control form-control-sm fw-semibold"
                                                   value="<c:out value='${section.title}'/>" required>
                                        </div>
                                        <div class="mb-2">
                                            <textarea name="content" class="form-control form-control-sm" rows="3" required><c:out value="${section.content}"/></textarea>
                                        </div>
                                        <div class="d-flex justify-content-between align-items-center">
                                            <div class="form-check">
                                                <input class="form-check-input" type="checkbox" name="visible" value="true"
                                                       ${section.visible ? 'checked' : ''}>
                                                <label class="form-check-label small">Show on page</label>
                                            </div>
                                            <button type="submit" class="btn btn-sm btn-outline-primary">Save Section</button>
                                        </div>
                                    </form>

                                    <form method="post"
                                          action="${pageContext.request.contextPath}/organization/events/${event.id}/landing-page/sections/${section.id}/delete"
                                          class="mt-2"
                                          onsubmit="return confirm('Delete this section?');">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                        <button type="submit" class="btn btn-sm btn-outline-danger">Remove Section</button>
                                    </form>
                                </div>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <div class="text-center py-5 text-muted">
                                No sections added yet. Use the form on the left to add About, Schedule, Speakers, FAQs, and more.
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
(function () {
    const container = document.getElementById("sectionsContainer");
    const orderInput = document.getElementById("sectionOrderInput");
    const saveBtn = document.getElementById("saveOrderBtn");
    if (!container) return;

    let dragged = null;
    container.querySelectorAll(".section-item").forEach(item => {
        item.addEventListener("dragstart", () => {
            dragged = item;
            item.classList.add("dragging");
        });
        item.addEventListener("dragend", () => {
            item.classList.remove("dragging");
            dragged = null;
            const ids = Array.from(container.querySelectorAll(".section-item"))
                .map(el => el.dataset.id);
            orderInput.value = ids.join(",");
            saveBtn.classList.remove("d-none");
        });
        item.addEventListener("dragover", e => {
            e.preventDefault();
            if (!dragged || dragged === item) return;
            const rect = item.getBoundingClientRect();
            const after = (e.clientY - rect.top) > rect.height / 2;
            container.insertBefore(dragged, after ? item.nextSibling : item);
        });
    });
})();
</script>

</body>
</html>
