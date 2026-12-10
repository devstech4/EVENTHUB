<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<%-- Ticket Category Selector --%>
<c:if test="${not empty tickets}">
    <div class="mb-4">
        <label class="form-label fw-semibold">
            Select Ticket Category <span class="text-danger">*</span>
        </label>
        <div class="row g-2">
            <c:forEach var="ticket" items="${tickets}" varStatus="loop">
                <c:set var="rem" value="${remainingMap[ticket.id]}"/>
                <div class="col-md-6">
                    <label class="border rounded-3 p-3 d-block h-100 ${rem <= 0 ? 'bg-light opacity-50' : 'bg-white'}" style="cursor:pointer;">
                        <div class="d-flex justify-content-between align-items-start">
                            <div class="form-check">
                                <input class="form-check-input" type="radio"
                                       name="ticketCategoryId"
                                       value="${ticket.id}"
                                       ${rem <= 0 ? 'disabled' : ''}
                                       ${loop.first and rem > 0 ? 'checked' : ''}
                                       required>
                                <span class="fw-bold"><c:out value="${ticket.name}"/></span>
                            </div>
                            <span class="badge ${rem > 0 ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger'}">
                                <c:choose>
                                    <c:when test="${rem > 0}">
                                        ${rem} left (Free)
                                    </c:when>
                                    <c:otherwise>
                                        Sold Out
                                    </c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                        <c:if test="${not empty ticket.description}">
                            <small class="text-muted d-block mt-1"><c:out value="${ticket.description}"/></small>
                        </c:if>
                    </label>
                </div>
            </c:forEach>
        </div>
    </div>
</c:if>

<%-- Participant Basic Fields --%>
<c:if test="${pageContext.request.userPrincipal == null}">
    <div class="row g-3 mb-4">
        <div class="col-md-6">
            <label for="attendeeName" class="form-label fw-semibold">
                Full Name <span class="text-danger">*</span>
            </label>
            <input type="text" class="form-control" id="attendeeName"
                   name="attendeeName" maxlength="150" required
                   placeholder="Enter your full name">
        </div>

        <div class="col-md-6">
            <label for="attendeeEmail" class="form-label fw-semibold">
                Email Address <span class="text-danger">*</span>
            </label>
            <input type="email" class="form-control" id="attendeeEmail"
                   name="attendeeEmail" maxlength="150" required
                   placeholder="Enter your email address">
        </div>

        <div class="col-md-6">
            <label for="attendeePhone" class="form-label fw-semibold">
                Phone Number
            </label>
            <input type="tel" class="form-control" id="attendeePhone"
                   name="attendeePhone" maxlength="20"
                   pattern="^[+0-9()\\-\\s]{7,20}$"
                   placeholder="+91 98765 43210">
        </div>
    </div>
</c:if>

<c:if test="${pageContext.request.userPrincipal != null}">
    <div class="mb-4">
        <label for="attendeePhone" class="form-label fw-semibold">Phone Number (optional)</label>
        <input type="tel" class="form-control" id="attendeePhone"
               name="attendeePhone" maxlength="20"
               pattern="^[+0-9()\\-\\s]{7,20}$"
               placeholder="+91 98765 43210">
    </div>
</c:if>

<%-- Dynamic Custom Form Fields --%>
<c:if test="${not empty fields}">
    <hr class="my-3">
    <h5 class="fw-bold mb-3">Additional Questions</h5>

    <c:forEach items="${fields}" var="field">
        <div class="mb-3">
            <label class="form-label fw-semibold">
                <c:out value="${field.label}"/>
                <c:if test="${field.required}"><span class="text-danger">*</span></c:if>
            </label>

            <c:choose>
                <%-- TEXT --%>
                <c:when test="${field.fieldType == 'TEXT'}">
                    <input type="text" class="form-control" name="answers[${field.id}]"
                           maxlength="3000" ${field.required ? 'required' : ''}
                           placeholder="Enter your answer">
                </c:when>

                <%-- TEXTAREA --%>
                <c:when test="${field.fieldType == 'TEXTAREA'}">
                    <textarea class="form-control" name="answers[${field.id}]" rows="3"
                              maxlength="3000" ${field.required ? 'required' : ''}
                              placeholder="Enter your detailed response"></textarea>
                </c:when>

                <%-- EMAIL --%>
                <c:when test="${field.fieldType == 'EMAIL'}">
                    <input type="email" class="form-control" name="answers[${field.id}]"
                           maxlength="3000" ${field.required ? 'required' : ''}
                           placeholder="name@example.com">
                </c:when>

                <%-- PHONE --%>
                <c:when test="${field.fieldType == 'PHONE'}">
                    <input type="tel" class="form-control" name="answers[${field.id}]"
                           maxlength="20" pattern="^[+0-9()\\-\\s]{7,20}$"
                           ${field.required ? 'required' : ''}
                           placeholder="+91 98765 43210">
                </c:when>

                <%-- NUMBER --%>
                <c:when test="${field.fieldType == 'NUMBER'}">
                    <input type="number" class="form-control" name="answers[${field.id}]"
                           ${field.required ? 'required' : ''} placeholder="Enter a number">
                </c:when>

                <%-- DATE --%>
                <c:when test="${field.fieldType == 'DATE'}">
                    <input type="date" class="form-control" name="answers[${field.id}]"
                           ${field.required ? 'required' : ''}>
                </c:when>

                <%-- DROPDOWN --%>
                <c:when test="${field.fieldType == 'DROPDOWN'}">
                    <select class="form-select" name="answers[${field.id}]" ${field.required ? 'required' : ''}>
                        <option value="">Select an option</option>
                        <c:forTokens items="${field.options}" delims="," var="option">
                            <option value="${option}"><c:out value="${option}"/></option>
                        </c:forTokens>
                    </select>
                </c:when>

                <%-- RADIO --%>
                <c:when test="${field.fieldType == 'RADIO'}">
                    <c:forTokens items="${field.options}" delims="," var="option">
                        <div class="form-check">
                            <input class="form-check-input" type="radio"
                                   name="answers[${field.id}]" value="${option}"
                                   ${field.required ? 'required' : ''}>
                            <label class="form-check-label"><c:out value="${option}"/></label>
                        </div>
                    </c:forTokens>
                </c:when>

                <%-- CHECKBOX --%>
                <c:when test="${field.fieldType == 'CHECKBOX'}">
                    <c:forTokens items="${field.options}" delims="," var="option">
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox"
                                   name="answers[${field.id}]" value="${option}">
                            <label class="form-check-label"><c:out value="${option}"/></label>
                        </div>
                    </c:forTokens>
                </c:when>

                <c:otherwise>
                    <input type="text" class="form-control" name="answers[${field.id}]"
                           ${field.required ? 'required' : ''}>
                </c:otherwise>
            </c:choose>
        </div>
    </c:forEach>
</c:if>
