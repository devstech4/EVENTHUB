<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Registration Confirmed - EventHub</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/qrcodejs@1.0.0/qrcode.min.js"></script>
</head>
<body class="bg-light">

<div class="container py-5" style="max-width: 720px;">
    <div class="card shadow border-0 rounded-4 overflow-hidden">
        <div class="bg-success text-white p-4 text-center">
            <i class="bi bi-check-circle-fill display-4 mb-2 d-block"></i>
            <h2 class="fw-bold mb-1">Registration Confirmed!</h2>
            <p class="mb-0">Your pass has been generated. Keep your Registration Code for entry.</p>
        </div>

        <div class="card-body p-4 p-md-5">
            <div class="row align-items-center g-4 mb-4">
                <div class="col-md-8">
                    <span class="badge bg-primary mb-2">
                        <c:out value="${not empty registration.ticketCategory ? registration.ticketCategory.name : 'General'}"/>
                    </span>
                    <h4 class="fw-bold mb-2"><c:out value="${event.title}"/></h4>
                    <p class="mb-1"><strong>Registration Code:</strong> <span class="font-monospace text-primary"><c:out value="${registration.registrationCode}"/></span></p>
                    <p class="mb-1"><strong>Participant:</strong>
                        <c:choose>
                            <c:when test="${not empty registration.attendee}">
                                <c:out value="${registration.attendee.fullName}"/> (<c:out value="${registration.attendee.email}"/>)
                            </c:when>
                            <c:otherwise>
                                <c:out value="${registration.attendeeName}"/> (<c:out value="${registration.attendeeEmail}"/>)
                            </c:otherwise>
                        </c:choose>
                    </p>
                    <p class="mb-1"><strong>Date:</strong> <c:out value="${event.eventDate}"/></p>
                    <p class="mb-0"><strong>Location:</strong> <c:out value="${event.location}"/></p>
                </div>

                <div class="col-md-4 text-center">
                    <div id="qrcode" class="d-inline-block p-2 border rounded bg-white"></div>
                    <button type="button" id="downloadQrBtn" class="btn btn-sm btn-outline-primary mt-2 w-100">
                        <i class="bi bi-download me-1"></i> Download QR Ticket
                    </button>
                </div>
            </div>

            <c:if test="${not empty answers}">
                <hr>
                <h6 class="fw-bold mb-3">Submitted Registration Details</h6>
                <div class="table-responsive">
                    <table class="table table-sm table-bordered">
                        <tbody>
                            <c:forEach var="ans" items="${answers}">
                                <tr>
                                    <th class="w-40 bg-light"><c:out value="${ans.formField.label}"/></th>
                                    <td><c:out value="${ans.answer}"/></td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:if>

            <c:if test="${not empty guestCancellationToken}">
                <div class="alert alert-info mt-3">
                    <strong>Need to cancel later?</strong>
                    <a href="${pageContext.request.contextPath}/guest/cancel-registration/${registration.id}?token=${guestCancellationToken}"
                       class="alert-link">Use this cancellation link</a> (valid for 24 hours).
                </div>
            </c:if>

            <div class="d-flex flex-wrap gap-2 mt-4">
                <c:if test="${not empty event.slug}">
                    <a href="${pageContext.request.contextPath}/event/${event.slug}" class="btn btn-outline-primary">
                        Back to Event Page
                    </a>
                </c:if>
                <a href="${pageContext.request.contextPath}/events" class="btn btn-primary">
                    Explore More Events
                </a>
            </div>
        </div>
    </div>
</div>

<script>
(function () {
    const payload = "EVENTHUB|CODE:${registration.registrationCode}|EVENT:${event.id}|REG:${registration.id}";
    const qrEl = document.getElementById("qrcode");
    if (typeof QRCode !== "undefined") {
        new QRCode(qrEl, { text: payload, width: 140, height: 140 });
    } else {
        qrEl.innerText = "${registration.registrationCode}";
    }

    document.getElementById("downloadQrBtn").addEventListener("click", function () {
        const canvas = qrEl.querySelector("canvas");
        const img = qrEl.querySelector("img");
        const dataUrl = canvas ? canvas.toDataURL("image/png") : (img ? img.src : null);
        if (!dataUrl) return;
        const link = document.createElement("a");
        link.href = dataUrl;
        link.download = "ticket-${registration.registrationCode}.png";
        link.click();
    });
})();
</script>

</body>
</html>
