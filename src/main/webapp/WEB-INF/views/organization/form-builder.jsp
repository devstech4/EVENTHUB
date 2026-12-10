
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Registration Form Builder</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/event.css">
</head>

<body class="bg-light">

<div class="container py-5">

    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h2>Registration Form Builder</h2>
            <p class="text-muted mb-0">
                Event:
                <strong><c:out value="${event.title}"/></strong>
            </p>
        </div>

        <a href="${pageContext.request.contextPath}/organization/manage-events"
           class="btn btn-secondary">
            Back to Events
        </a>
    </div>

    <!-- Messages -->

    <c:if test="${not empty successMessage}">
        <div class="alert alert-success">
            <c:out value="${successMessage}"/>
        </div>
    </c:if>

    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger">
            <c:out value="${errorMessage}"/>
        </div>
    </c:if>

    <!-- Add Field Form -->

    <div class="card shadow-sm mb-4">

        <div class="card-header bg-primary text-white">
            <h5 class="mb-0">Add Registration Field</h5>
        </div>

        <div class="card-body">

            <form method="post"
                  action="${pageContext.request.contextPath}/organization/events/${event.id}/form-builder/add">

                <input type="hidden"
                       name="${_csrf.parameterName}"
                       value="${_csrf.token}">

                <div class="row">

                    <div class="col-md-6 mb-3">
                        <label class="form-label">Field Label *</label>

                        <input type="text"
                               name="label"
                               class="form-control"
                               maxlength="150"
                               placeholder="Example: Full Name"
                               required>
                    </div>

                    <div class="col-md-6 mb-3">
                        <label class="form-label">Field Type *</label>

                        <select name="fieldType"
                                id="fieldType"
                                class="form-select"
                                required>

                            <option value="">Select Field Type</option>

                            <c:forEach items="${fieldTypes}" var="type">
                                <option value="${type}">
                                    <c:out value="${type}"/>
                                </option>
                            </c:forEach>

                        </select>
                    </div>

                </div>

                <div class="mb-3"
                     id="optionsContainer"
                     style="display:none;">

                    <label class="form-label">
                        Field Options
                    </label>

                    <textarea name="options"
                              id="options"
                              class="form-control"
                              rows="3"
                              maxlength="2000"
                              placeholder="Java, Python, JavaScript"></textarea>

                    <small class="text-muted">
                        Separate each option with a comma.
                    </small>
                </div>

                <div class="row">

                    <div class="col-md-6 mb-3">
                        <label class="form-label">
                            Display Order
                        </label>

                        <input type="number"
                               name="displayOrder"
                               class="form-control"
                               value="0"
                               min="0">
                    </div>

                    <div class="col-md-6 mb-3 d-flex align-items-center">
                        <div class="form-check mt-4">

                            <input type="checkbox"
                                   name="required"
                                   value="true"
                                   class="form-check-input"
                                   id="required">

                            <label class="form-check-label"
                                   for="required">
                                Required Field
                            </label>

                        </div>
                    </div>

                </div>

                <button type="submit" class="btn btn-primary">
                    Add Field
                </button>

            </form>

        </div>
    </div>

    <!-- Existing Fields -->

    <div class="card shadow-sm">

        <div class="card-header">
            <h5 class="mb-0">Existing Registration Fields</h5>
        </div>

        <div class="card-body">

            <c:choose>

                <c:when test="${empty fields}">
                    <div class="alert alert-info">
                        No custom fields added yet.
                    </div>
                </c:when>

                <c:otherwise>

                    <div class="table-responsive">

                        <table class="table table-bordered table-hover align-middle">

                            <thead class="table-light">
                                <tr>
                                    <th>Order</th>
                                    <th>Label</th>
                                    <th>Type</th>
                                    <th>Required</th>
                                    <th>Options</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>

                            <tbody>

                                <c:forEach items="${fields}" var="field">

                                    <tr>

                                        <td>
                                            <c:out value="${field.displayOrder}"/>
                                        </td>

                                        <td>
                                            <c:out value="${field.label}"/>
                                        </td>

                                        <td>
                                            <c:out value="${field.fieldType}"/>
                                        </td>

                                        <td>
                                            <c:choose>
                                                <c:when test="${field.required}">
                                                    <span class="badge bg-success">
                                                        Yes
                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-secondary">
                                                        No
                                                    </span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>

                                        <td>
                                            <c:out value="${field.options}"/>
                                        </td>

                                        <td>

                                            <button type="button"
                                                    class="btn btn-sm btn-warning mb-1"
                                                    onclick="editField(
                                                        '${field.id}',
                                                        '${field.label}',
                                                        '${field.fieldType}',
                                                        '${field.required}',
                                                        '${field.displayOrder}',
                                                        '${field.options}'
                                                    )">
                                                Edit
                                            </button>

                                            <form method="post"
                                                  action="${pageContext.request.contextPath}/organization/events/${event.id}/form-builder/delete/${field.id}"
                                                  class="d-inline"
                                                  onsubmit="return confirm('Delete this field?');">

                                                <input type="hidden"
                                                       name="${_csrf.parameterName}"
                                                       value="${_csrf.token}">

                                                <button type="submit"
                                                        class="btn btn-sm btn-danger">
                                                    Delete
                                                </button>

                                            </form>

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

<input type="hidden" id="eventId" value="${event.id}">
    <!-- Edit Field Modal -->

    <div class="modal fade" id="editFieldModal" tabindex="-1">

        <div class="modal-dialog">

            <div class="modal-content">

                <div class="modal-header">
                    <h5 class="modal-title">Edit Registration Field</h5>

                    <button type="button"
                            class="btn-close"
                            data-bs-dismiss="modal">
                    </button>
                </div>

                <div class="modal-body">

                    <form id="editFieldForm" method="post">

                        <input type="hidden"
                               name="${_csrf.parameterName}"
                               value="${_csrf.token}">

                        <div class="mb-3">
                            <label class="form-label">Field Label</label>

                            <input type="text"
                                   name="label"
                                   id="editLabel"
                                   class="form-control"
                                   maxlength="150"
                                   required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Field Type</label>

                            <select name="fieldType"
                                    id="editFieldType"
                                    class="form-select"
                                    required>

                                <c:forEach items="${fieldTypes}" var="type">
                                    <option value="${type}">
                                        <c:out value="${type}"/>
                                    </option>
                                </c:forEach>

                            </select>
                        </div>

                        <div class="mb-3" id="editOptionsContainer">
                            <label class="form-label">Options</label>

                            <textarea name="options"
                                      id="editOptions"
                                      class="form-control"
                                      maxlength="2000"
                                      rows="3"></textarea>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Display Order</label>

                            <input type="number"
                                   name="displayOrder"
                                   id="editDisplayOrder"
                                   class="form-control"
                                   min="0">
                        </div>

                        <div class="form-check mb-3">
                            <input type="checkbox"
                                   name="required"
                                   value="true"
                                   id="editRequired"
                                   class="form-check-input">

                            <label class="form-check-label"
                                   for="editRequired">
                                Required Field
                            </label>
                        </div>

                        <button type="submit" class="btn btn-primary">
                            Update Field
                        </button>

                    </form>

                </div>

            </div>
        </div>
    </div>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<script src="${pageContext.request.contextPath}/js/form-builder.js"></script>

</body>
</html>
