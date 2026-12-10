
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Registration Answers | EventHub</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <style>
        body {
            background-color: #f5f7fb;
        }

        .page-header {
            background: #ffffff;
            padding: 25px;
            border-radius: 12px;
            margin-bottom: 25px;
        }

        .content-card {
            background: #ffffff;
            border: none;
            border-radius: 12px;
            margin-bottom: 25px;
        }

        .info-label {
            color: #6c757d;
            font-weight: 600;
        }

        .answer-value {
            white-space: pre-wrap;
            overflow-wrap: anywhere;
        }

        .table th {
            background-color: #f1f4f9;
        }
    </style>
</head>

<body>

<div class="container py-5">

    <!-- Page Header -->
    <div class="page-header shadow-sm">

        <div class="d-flex justify-content-between align-items-center flex-wrap gap-3">

            <div>
                <h2 class="mb-2">Registration Answers</h2>

                <p class="text-muted mb-0">
                    View attendee information and submitted answers.
                </p>
            </div>

            <a href="${pageContext.request.contextPath}/organization/event-registrations/${registration.event.id}"
               class="btn btn-outline-primary">
                Back to Registrations
            </a>

        </div>

    </div>


    <!-- Event Information -->
    <div class="card content-card shadow-sm">

        <div class="card-body">

            <h4 class="mb-3">Event Information</h4>

            <p>
                <span class="info-label">Event Title:</span>
                <c:out value="${registration.event.title}" />
            </p>

            <p class="mb-0">
                <span class="info-label">Event Location:</span>
                <c:out value="${registration.event.location}" />
            </p>

        </div>

    </div>


    <!-- Attendee Information -->
    <div class="card content-card shadow-sm">

        <div class="card-body">

            <h4 class="mb-3">Attendee Information</h4>

            <c:choose>

                <%-- Logged-in attendee --%>
                <c:when test="${not empty registration.attendee}">

                    <p>
                        <span class="info-label">Name:</span>
                        <c:out value="${registration.attendee.fullName}" />
                    </p>

                    <p>
                        <span class="info-label">Email:</span>
                        <c:out value="${registration.attendee.email}" />
                    </p>

                    <span class="badge bg-primary">
                        Registered User
                    </span>

                </c:when>

                <%-- Guest attendee --%>
                <c:otherwise>

                    <p>
                        <span class="info-label">Name:</span>
                        <c:out value="${registration.attendeeName}" />
                    </p>

                    <p>
                        <span class="info-label">Email:</span>
                        <c:out value="${registration.attendeeEmail}" />
                    </p>

                    <span class="badge bg-info text-dark">
                        Guest Visitor
                    </span>

                </c:otherwise>

            </c:choose>

            <hr>

            <p>
                <span class="info-label">Registration ID:</span>
                <c:out value="${registration.id}" />
            </p>

            <p class="mb-0">
                <span class="info-label">Registration Status:</span>

                <c:choose>
                    <c:when test="${registration.status == 'REGISTERED'}">
                        <span class="badge bg-success">Registered</span>
                    </c:when>

                    <c:otherwise>
                        <span class="badge bg-secondary">
                            <c:out value="${registration.status}" />
                        </span>
                    </c:otherwise>
                </c:choose>
            </p>

        </div>

    </div>


    <!-- Dynamic Registration Answers -->
    <div class="card content-card shadow-sm">

        <div class="card-body">

            <h4 class="mb-4">Submitted Form Answers</h4>

            <c:choose>

                <c:when test="${not empty answers}">

                    <div class="table-responsive">

                        <table class="table table-bordered table-hover align-middle">

                            <thead>
                                <tr>
                                    <th style="width: 10%;">#</th>
                                    <th style="width: 40%;">Question</th>
                                    <th>Answer</th>
                                </tr>
                            </thead>

                            <tbody>

                                <c:forEach items="${answers}" var="answer" varStatus="status">

                                    <tr>

                                        <td>
                                            <c:out value="${status.count}" />
                                        </td>

                                        <td>
                                            <strong>
                                                <c:out value="${answer.formField.label}" />
                                            </strong>
                                        </td>

                                        <td>
                                            <div class="answer-value">
                                                <c:choose>
                                                    <c:when test="${not empty answer.answer}">
                                                        <c:out value="${answer.answer}" />
                                                    </c:when>

                                                    <c:otherwise>
                                                        <span class="text-muted">
                                                            No answer provided
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                        </td>

                                    </tr>

                                </c:forEach>

                            </tbody>

                        </table>

                    </div>

                </c:when>

                <c:otherwise>

                    <div class="alert alert-info mb-0">
                        No custom registration answers were submitted.
                    </div>

                </c:otherwise>

            </c:choose>

        </div>

    </div>


    <!-- Bottom Navigation -->
    <div class="text-center">

        <a href="${pageContext.request.contextPath}/organization/event-registrations/${registration.event.id}"
           class="btn btn-primary">
            Back to Event Registrations
        </a>

    </div>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>
