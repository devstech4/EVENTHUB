<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Organizer Profile - EventHub Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
</head>
<body>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/WEB-INF/views/admin/admin-sidebar.jsp">
            <jsp:param name="active" value="organizers"/>
        </jsp:include>

        <div class="col-lg-10 p-4">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h2 class="fw-bold mb-0">Organizer Profile</h2>
                <a href="${pageContext.request.contextPath}/admin/organizers" class="btn btn-outline-secondary">Back to Organizers</a>
            </div>

            <div class="admin-card p-4 mb-4">
                <div class="d-flex align-items-center gap-3 mb-3">
                    <c:if test="${not empty organization and not empty organization.logoUrl}">
                        <img src="${pageContext.request.contextPath}${organization.logoUrl}"
                             alt="Logo" style="width:64px;height:64px;object-fit:cover;border-radius:10px;">
                    </c:if>
                    <div>
                        <h4 class="fw-bold mb-0">
                            <c:out value="${not empty organization ? organization.organizationName : organizer.fullName}"/>
                        </h4>
                        <span class="text-muted">Contact: <c:out value="${organizer.fullName}"/> (<c:out value="${organizer.email}"/>)</span>
                    </div>
                </div>
                <c:if test="${not empty organization}">
                    <p class="mb-1"><strong>Phone:</strong> <c:out value="${organization.phone}"/></p>
                    <p class="mb-1"><strong>Website:</strong> <c:out value="${organization.website}"/></p>
                    <p class="mb-1"><strong>Address:</strong> <c:out value="${organization.address}"/></p>
                    <p class="mb-0"><strong>Description:</strong> <c:out value="${organization.description}"/></p>
                </c:if>
            </div>

            <div class="admin-card p-4">
                <h5 class="fw-bold mb-3">Organizer-Created Events (${events.size()})</h5>
                <c:choose>
                    <c:when test="${empty events}">
                        <p class="text-muted mb-0">No events created by this organizer yet.</p>
                    </c:when>
                    <c:otherwise>
                        <div class="table-responsive">
                            <table class="table table-bordered align-middle">
                                <thead class="table-light">
                                    <tr>
                                        <th>Title</th>
                                        <th>Category</th>
                                        <th>Date</th>
                                        <th>Capacity</th>
                                        <th>Status</th>
                                        <th>Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="e" items="${events}">
                                        <tr>
                                            <td class="fw-semibold"><c:out value="${e.title}"/></td>
                                            <td><c:out value="${e.category}"/></td>
                                            <td class="small"><c:out value="${e.eventDate}"/></td>
                                            <td><c:out value="${e.capacity}"/></td>
                                            <td><span class="badge bg-secondary"><c:out value="${e.status}"/></span></td>
                                            <td>
                                                <a href="${pageContext.request.contextPath}/admin/events/${e.id}"
                                                   class="btn btn-sm btn-outline-primary">View Event</a>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

</body>
</html>
