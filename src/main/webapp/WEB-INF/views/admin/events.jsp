<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Event Management - EventHub Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
</head>
<body>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/WEB-INF/views/admin/admin-sidebar.jsp">
            <jsp:param name="active" value="events"/>
        </jsp:include>

        <div class="col-lg-10 p-4">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <div>
                    <h2 class="fw-bold mb-1">Event Management</h2>
                    <p class="text-muted mb-0">Total Events: <strong><c:out value="${totalEvents}"/></strong></p>
                </div>
                <a href="${pageContext.request.contextPath}/admin/pending-events" class="btn btn-warning">Pending Approvals</a>
            </div>

            <c:if test="${not empty successMessage}">
                <div class="alert alert-success"><c:out value="${successMessage}"/></div>
            </c:if>
            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger"><c:out value="${errorMessage}"/></div>
            </c:if>

            <!-- Search & Status Filter -->
            <div class="admin-card p-3 mb-4">
                <form method="get" action="${pageContext.request.contextPath}/admin/events" class="row g-2 align-items-end">
                    <div class="col-md-5">
                        <label class="form-label small fw-semibold">Search by Name, Category, or Location</label>
                        <input type="text" name="keyword" class="form-control" value="<c:out value='${keyword}'/>"
                               placeholder="Search events...">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label small fw-semibold">Event Status</label>
                        <select name="status" class="form-select">
                            <option value="">All Statuses</option>
                            <option value="PENDING" ${selectedStatus == 'PENDING' ? 'selected' : ''}>PENDING</option>
                            <option value="APPROVED" ${selectedStatus == 'APPROVED' ? 'selected' : ''}>APPROVED</option>
                            <option value="REJECTED" ${selectedStatus == 'REJECTED' ? 'selected' : ''}>REJECTED</option>
                        </select>
                    </div>
                    <div class="col-md-3 d-flex gap-2">
                        <button type="submit" class="btn btn-primary w-100">Filter</button>
                        <a href="${pageContext.request.contextPath}/admin/events" class="btn btn-outline-secondary">Reset</a>
                    </div>
                </form>
            </div>

            <div class="admin-card p-4">
                <div class="table-responsive">
                    <table class="table table-hover align-middle">
                        <thead class="table-light">
                            <tr>
                                <th>Event</th>
                                <th>Category &amp; Mode</th>
                                <th>Date &amp; Location</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty events}">
                                    <tr><td colspan="5" class="text-center text-muted py-4">No events found.</td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="event" items="${events}">
                                        <tr>
                                            <td>
                                                <div class="fw-bold"><c:out value="${event.title}"/></div>
                                                <small class="text-muted">Cap: <c:out value="${event.capacity}"/></small>
                                            </td>
                                            <td>
                                                <span class="badge bg-primary-subtle text-primary"><c:out value="${event.category}"/></span>
                                                <span class="badge bg-secondary-subtle text-dark"><c:out value="${event.eventMode}"/></span>
                                            </td>
                                            <td class="small">
                                                <div><c:out value="${event.eventDate}"/></div>
                                                <div class="text-muted"><c:out value="${event.location}"/></div>
                                            </td>
                                            <td>
                                                <span class="badge ${event.status == 'APPROVED' ? 'bg-success' : (event.status == 'REJECTED' ? 'bg-danger' : 'bg-warning text-dark')}">
                                                    <c:out value="${event.status}"/>
                                                </span>
                                                <c:if test="${event.status == 'REJECTED' and not empty event.rejectionReason}">
                                                    <div class="small text-danger mt-1"><c:out value="${event.rejectionReason}"/></div>
                                                </c:if>
                                            </td>
                                            <td>
                                                <div class="d-flex flex-wrap gap-1">
                                                    <a href="${pageContext.request.contextPath}/admin/events/${event.id}"
                                                       class="btn btn-sm btn-outline-primary">Details</a>
                                                    <a href="${pageContext.request.contextPath}/admin/events/${event.id}/edit"
                                                       class="btn btn-sm btn-outline-warning">Edit</a>

                                                    <c:if test="${event.status != 'APPROVED'}">
                                                        <form method="post" action="${pageContext.request.contextPath}/admin/approve-event/${event.id}" class="d-inline">
                                                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                            <input type="hidden" name="redirectTo" value="/admin/events">
                                                            <button type="submit" class="btn btn-sm btn-success">Approve</button>
                                                        </form>
                                                    </c:if>

                                                    <c:if test="${event.status != 'REJECTED'}">
                                                        <button type="button" class="btn btn-sm btn-outline-danger"
                                                                data-bs-toggle="modal" data-bs-target="#rejectModal"
                                                                onclick="document.getElementById('rejectForm').action='${pageContext.request.contextPath}/admin/reject-event/${event.id}';">
                                                            Reject
                                                        </button>
                                                    </c:if>

                                                    <form method="post" action="${pageContext.request.contextPath}/admin/events/${event.id}/delete"
                                                          class="d-inline" onsubmit="return confirm('Delete this event and all its registrations?');">
                                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                        <button type="submit" class="btn btn-sm btn-danger">Delete</button>
                                                    </form>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Reject with Reason Modal -->
<div class="modal fade" id="rejectModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <form id="rejectForm" method="post" action="">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                <input type="hidden" name="redirectTo" value="/admin/events">
                <div class="modal-header">
                    <h5 class="modal-title">Reject Event</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <label class="form-label fw-semibold">Rejection Reason *</label>
                    <textarea name="reason" class="form-control" rows="3" required
                              placeholder="Provide a clear reason for rejecting or taking down this event..."></textarea>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-danger">Confirm Rejection</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
