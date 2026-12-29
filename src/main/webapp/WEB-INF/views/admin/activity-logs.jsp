<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Activity Logs - EventHub Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
</head>
<body>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/WEB-INF/views/admin/admin-sidebar.jsp">
            <jsp:param name="active" value="logs"/>
        </jsp:include>

        <div class="col-lg-10 p-4">
            <h2 class="fw-bold mb-1">Admin Activity Logs</h2>
            <p class="text-muted mb-4">Audit trail of event approvals/rejections, account status changes, deletions, and report exports.</p>

            <div class="admin-card p-3 mb-4">
                <form method="get" action="${pageContext.request.contextPath}/admin/logs" class="row g-2 align-items-end">
                    <div class="col-md-5">
                        <label class="form-label small fw-semibold">Search Activity History</label>
                        <input type="text" name="keyword" class="form-control" value="<c:out value='${keyword}'/>"
                               placeholder="Search description, admin email, or target...">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label small fw-semibold">Action Type</label>
                        <select name="actionType" class="form-select">
                            <option value="">All Actions</option>
                            <c:forEach var="act" items="${actionTypes}">
                                <option value="${act}" ${selectedActionType == act ? 'selected' : ''}>
                                    <c:out value="${act}"/>
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-md-3 d-flex gap-2">
                        <button type="submit" class="btn btn-primary w-100">Filter</button>
                        <a href="${pageContext.request.contextPath}/admin/logs" class="btn btn-outline-secondary">Reset</a>
                    </div>
                </form>
            </div>

            <div class="admin-card p-4">
                <div class="table-responsive">
                    <table class="table table-hover align-middle">
                        <thead class="table-light">
                            <tr>
                                <th>Date &amp; Time</th>
                                <th>Admin</th>
                                <th>Action</th>
                                <th>Target</th>
                                <th>Description</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty logs}">
                                    <tr><td colspan="5" class="text-center text-muted py-4">No activity logs recorded yet.</td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="log" items="${logs}">
                                        <tr>
                                            <td class="small text-muted"><c:out value="${log.createdAt}"/></td>
                                            <td class="small"><c:out value="${log.adminEmail}"/></td>
                                            <td><span class="badge bg-primary-subtle text-primary"><c:out value="${log.actionType}"/></span></td>
                                            <td class="small">
                                                <c:out value="${log.targetType}"/>
                                                <c:if test="${not empty log.targetId}">#<c:out value="${log.targetId}"/></c:if>
                                            </td>
                                            <td><c:out value="${log.description}"/></td>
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

</body>
</html>
