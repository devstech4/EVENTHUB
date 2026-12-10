<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<div style="background:#111827;color:#fff;padding:10px 18px;display:flex;justify-content:space-between;align-items:center;font-family:sans-serif;font-size:14px;">
    <div>
        <strong>PREVIEW MODE</strong> &mdash;
        Status: ${event.landingPagePublished ? 'Published' : 'Draft (Unpublished)'}
    </div>
    <div style="display:flex;gap:10px;">
        <a href="${pageContext.request.contextPath}/organization/events/${event.id}/landing-page"
           style="color:#93c5fd;text-decoration:none;font-weight:600;">
            &larr; Back to Landing Page Builder
        </a>
    </div>
</div>

<jsp:include page="/WEB-INF/views/events/public-event.jsp"/>
