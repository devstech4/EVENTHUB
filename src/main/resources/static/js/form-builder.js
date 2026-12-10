
const fieldType = document.getElementById("fieldType");
const optionsContainer = document.getElementById("optionsContainer");

const editFieldType = document.getElementById("editFieldType");
const editOptionsContainer = document.getElementById("editOptionsContainer");

function updateOptionsVisibility(selectElement, container) {

    const selectedType = selectElement.value;

    if (
        selectedType === "DROPDOWN" ||
        selectedType === "RADIO" ||
        selectedType === "CHECKBOX"
    ) {
        container.style.display = "block";
    } else {
        container.style.display = "none";
    }
}

fieldType.addEventListener("change", function () {
    updateOptionsVisibility(fieldType, optionsContainer);
});

editFieldType.addEventListener("change", function () {
    updateOptionsVisibility(editFieldType, editOptionsContainer);
});

function editField(id, label, type, required, order, options) {

    document.getElementById("editLabel").value = label;
    document.getElementById("editFieldType").value = type;
    document.getElementById("editRequired").checked =
        required === "true";

    document.getElementById("editDisplayOrder").value = order;
    document.getElementById("editOptions").value = options || "";

	const eventId = document.getElementById("eventId").value;

	const contextPath =
	    document.querySelector('input[name="_csrf"]')
	        .closest("form").action
	        .split("/organization/")[0];

	document.getElementById("editFieldForm").action =
	    contextPath +
	    "/organization/events/" +
	    eventId +
	    "/form-builder/update/" + id;

    updateOptionsVisibility(editFieldType, editOptionsContainer);

    const modal = new bootstrap.Modal(
        document.getElementById("editFieldModal")
    );

    modal.show();
}
