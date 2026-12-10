<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Ticket Categories &amp; Capacity - EventHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/event.css">
</head>
<body class="bg-light">

<div class="container py-5">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
            <h2 class="fw-bold mb-1">Ticket Categories &amp; Capacity</h2>
            <p class="text-muted mb-0">
                Event: <strong><c:out value="${event.title}"/></strong>
                <span class="ms-2 badge bg-info text-dark">All Tickets Free</span>
            </p>
        </div>
        <div class="d-flex gap-2">
            <a href="${pageContext.request.contextPath}/organization/events/${event.id}/landing-page"
               class="btn btn-outline-primary">Landing Page Builder</a>
            <a href="${pageContext.request.contextPath}/organization/events/${event.id}/form-builder"
               class="btn btn-outline-primary">Form Builder</a>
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
        <!-- Event Capacity & Registration Window -->
        <div class="col-lg-5">
            <div class="card shadow-sm border-0 rounded-3 mb-4">
                <div class="card-header bg-dark text-white">
                    <h5 class="mb-0"><i class="bi bi-sliders me-2"></i>Overall Capacity &amp; Registration Window</h5>
                </div>
                <div class="card-body">
                    <form method="post" action="${pageContext.request.contextPath}/organization/events/${event.id}/tickets/settings">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Maximum Event Registration Limit *</label>
                            <input type="number" name="capacity" class="form-control" min="1"
                                   value="${event.capacity}" required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Registration Start Date &amp; Time</label>
                            <input type="datetime-local" name="registrationStartDate" class="form-control"
                                   value="${event.registrationStartDate}">
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Registration End Date &amp; Time</label>
                            <input type="datetime-local" name="registrationEndDate" class="form-control"
                                   value="${event.registrationEndDate}">
                        </div>

                        <div class="form-check form-switch mb-3">
                            <input class="form-check-input" type="checkbox" id="registrationsClosed"
                                   name="registrationsClosed" value="true"
                                   ${event.registrationsClosed ? 'checked' : ''}>
                            <label class="form-check-label fw-semibold" for="registrationsClosed">
                                Close registrations manually
                            </label>
                        </div>

                        <button type="submit" class="btn btn-dark w-100">Save Capacity &amp; Window</button>
                    </form>
                </div>
            </div>

            <!-- Add Ticket Category -->
            <div class="card shadow-sm border-0 rounded-3">
                <div class="card-header bg-primary text-white">
                    <h5 class="mb-0"><i class="bi bi-ticket-perforated me-2"></i>Add Ticket Category</h5>
                </div>
                <div class="card-body">
                    <form method="post" action="${pageContext.request.contextPath}/organization/events/${event.id}/tickets/add">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Category Name *</label>
                            <input type="text" name="name" class="form-control" maxlength="100"
                                   placeholder="e.g. General, Student Pass, VIP" required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Description</label>
                            <input type="text" name="description" class="form-control" maxlength="500"
                                   placeholder="Optional perks or eligibility">
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Ticket Quantity *</label>
                            <input type="number" name="quantity" class="form-control" min="1"
                                   placeholder="e.g. 100" required>
                        </div>

                        <button type="submit" class="btn btn-primary w-100">
                            <i class="bi bi-plus-circle me-1"></i> Add Ticket Category
                        </button>
                    </form>
                </div>
            </div>
        </div>

        <!-- Existing Ticket Categories -->
        <div class="col-lg-7">
            <div class="card shadow-sm border-0 rounded-3">
                <div class="card-header bg-white border-bottom py-3">
                    <h5 class="mb-0 fw-bold">Configured Ticket Categories</h5>
                </div>
                <div class="card-body">
                    <c:choose>
                        <c:when test="${not empty tickets}">
                            <c:forEach var="ticket" items="${tickets}">
                                <div class="border rounded-3 p-3 mb-3 bg-white">
                                    <form method="post" action="${pageContext.request.contextPath}/organization/events/${event.id}/tickets/${ticket.id}/update">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">

                                        <div class="d-flex justify-content-between align-items-center mb-2">
                                            <span class="badge ${ticket.active ? 'bg-success' : 'bg-secondary'}">
                                                ${ticket.active ? 'Active' : 'Inactive'}
                                            </span>
                                            <span class="small text-muted">
                                                Registered: <strong>${usedMap[ticket.id]}</strong> &middot;
                                                Remaining: <strong>${remainingMap[ticket.id]}</strong>
                                            </span>
                                        </div>

                                        <div class="row g-2 align-items-end">
                                            <div class="col-md-4">
                                                <label class="form-label small mb-1">Name</label>
                                                <input type="text" name="name" class="form-control form-control-sm"
                                                       value="<c:out value='${ticket.name}'/>" required>
                                            </div>
                                            <div class="col-md-4">
                                                <label class="form-label small mb-1">Description</label>
                                                <input type="text" name="description" class="form-control form-control-sm"
                                                       value="<c:out value='${ticket.description}'/>">
                                            </div>
                                            <div class="col-md-2">
                                                <label class="form-label small mb-1">Quantity</label>
                                                <input type="number" name="quantity" class="form-control form-control-sm"
                                                       min="1" value="${ticket.quantity}" required>
                                            </div>
                                            <div class="col-md-2">
                                                <div class="form-check mb-2">
                                                    <input class="form-check-input" type="checkbox" name="active" value="true"
                                                           ${ticket.active ? 'checked' : ''}>
                                                    <label class="form-check-label small">Active</label>
                                                </div>
                                            </div>
                                        </div>

                                        <div class="mt-2 d-flex gap-2">
                                            <button type="submit" class="btn btn-sm btn-outline-primary">Save</button>
                                        </div>
                                    </form>

                                    <form method="post"
                                          action="${pageContext.request.contextPath}/organization/events/${event.id}/tickets/${ticket.id}/delete"
                                          class="mt-2 d-inline"
                                          onsubmit="return confirm('Delete this ticket category?');">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                        <button type="submit" class="btn btn-sm btn-outline-danger">Delete</button>
                                    </form>
                                </div>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <div class="text-center py-4 text-muted">
                                No ticket categories configured yet. Add one using the form on the left.
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </div>
</div>

</body>
</html>
