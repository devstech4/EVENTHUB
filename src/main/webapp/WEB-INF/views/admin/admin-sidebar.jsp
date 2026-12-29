<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<style>
    body { background: #f1f5f9; font-family: 'Segoe UI', Inter, Arial, sans-serif; }
    .admin-sidebar { min-height: 100vh; background: #0f172a; color: #e2e8f0; padding: 22px 14px; }
    .admin-sidebar .brand { font-size: 20px; font-weight: 700; color: #fff; margin-bottom: 24px; display: flex; align-items: center; gap: 8px; }
    .admin-sidebar a { display: flex; align-items: center; gap: 10px; color: #cbd5e1; text-decoration: none; padding: 10px 12px; border-radius: 8px; margin-bottom: 4px; font-size: 14px; }
    .admin-sidebar a:hover, .admin-sidebar a.active { background: #1e3a8a; color: #fff; }
    .admin-logout-btn { width: 100%; display: flex; align-items: center; gap: 10px; text-align: left; background: transparent; border: none; color: #fca5a5; padding: 10px 12px; border-radius: 8px; font-size: 14px; }
    .admin-logout-btn:hover { background: rgba(239,68,68,0.15); color: #fecaca; }
    .admin-card { border: none; border-radius: 14px; background: #fff; box-shadow: 0 2px 10px rgba(15,23,42,0.05); }
</style>

<div class="col-lg-2 admin-sidebar">
    <div class="brand">
        <i class="bi bi-shield-check text-primary"></i>
        <span>EventHub Admin</span>
    </div>

    <a href="${pageContext.request.contextPath}/admin/dashboard" class="${param.active == 'dashboard' ? 'active' : ''}">
        <i class="bi bi-speedometer2"></i> Dashboard
    </a>
    <a href="${pageContext.request.contextPath}/admin/users" class="${param.active == 'users' ? 'active' : ''}">
        <i class="bi bi-people"></i> User Management
    </a>
    <a href="${pageContext.request.contextPath}/admin/organizers" class="${param.active == 'organizers' ? 'active' : ''}">
        <i class="bi bi-building"></i> Organizers
    </a>
    <a href="${pageContext.request.contextPath}/admin/attendees" class="${param.active == 'attendees' ? 'active' : ''}">
        <i class="bi bi-person-badge"></i> Attendees
    </a>
    <a href="${pageContext.request.contextPath}/admin/events" class="${param.active == 'events' ? 'active' : ''}">
        <i class="bi bi-calendar-event"></i> Event Management
    </a>
    <a href="${pageContext.request.contextPath}/admin/pending-events" class="${param.active == 'pending' ? 'active' : ''}">
        <i class="bi bi-hourglass-split"></i> Pending Approvals
    </a>
    <a href="${pageContext.request.contextPath}/admin/registrations" class="${param.active == 'registrations' ? 'active' : ''}">
        <i class="bi bi-ticket-detailed"></i> Registrations
    </a>
    <a href="${pageContext.request.contextPath}/admin/reports" class="${param.active == 'reports' ? 'active' : ''}">
        <i class="bi bi-file-earmark-bar-graph"></i> Reports (PDF/Excel)
    </a>
    <a href="${pageContext.request.contextPath}/admin/logs" class="${param.active == 'logs' ? 'active' : ''}">
        <i class="bi bi-journal-text"></i> Activity Logs
    </a>
    <a href="${pageContext.request.contextPath}/admin/profile" class="${param.active == 'profile' ? 'active' : ''}">
        <i class="bi bi-person-gear"></i> Admin Profile
    </a>

    <hr class="border-secondary my-3">

    <a href="${pageContext.request.contextPath}/events">
        <i class="bi bi-globe"></i> Public Site
    </a>

    <form action="${pageContext.request.contextPath}/logout" method="post" class="mt-1">
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
        <button type="submit" class="admin-logout-btn">
            <i class="bi bi-box-arrow-right"></i> Logout
        </button>
    </form>
</div>
