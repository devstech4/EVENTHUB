
package com.eventhub.dto;

import com.eventhub.entity.FormFieldType;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public class EventFormFieldRequest {

    @NotBlank(message = "Field label is required")
    @Size(max = 150, message = "Label cannot exceed 150 characters")
    private String label;

    @NotNull(message = "Please select a field type")
    private FormFieldType fieldType;

    private boolean required;

    @Size(max = 2000, message = "Options are too long")
    private String options;

    private Integer displayOrder;

    public String getLabel() {
        return label;
    }

    public void setLabel(String label) {
        this.label = label;
    }

    public FormFieldType getFieldType() {
        return fieldType;
    }

    public void setFieldType(FormFieldType fieldType) {
        this.fieldType = fieldType;
    }

    public boolean isRequired() {
        return required;
    }

    public void setRequired(boolean required) {
        this.required = required;
    }

    public String getOptions() {
        return options;
    }

    public void setOptions(String options) {
        this.options = options;
    }

    public Integer getDisplayOrder() {
        return displayOrder;
    }

    public void setDisplayOrder(Integer displayOrder) {
        this.displayOrder = displayOrder;
    }
}
