package com.miniecommerce.ecommerce.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AttributeValueRequest {

    @NotNull(message = "Attribute type ID is required")
    private Long attributeTypeId;

    @NotBlank(message = "Value is required")
    @Size(max = 50, message = "Value must be at most 50 characters")
    private String value;

    @NotBlank(message = "Display value is required")
    @Size(max = 100, message = "Display value must be at most 100 characters")
    private String displayValue;

    @Pattern(regexp = "^#[0-9A-Fa-f]{6}$", message = "Color code must be in hex format (e.g., #FF0000)")
    private String colorCode;

    @Builder.Default
    private Integer sortOrder = 0;

    @Builder.Default
    private Boolean isActive = true;
}
