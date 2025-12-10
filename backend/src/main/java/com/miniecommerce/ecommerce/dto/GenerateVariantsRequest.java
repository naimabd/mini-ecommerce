package com.miniecommerce.ecommerce.dto;

import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GenerateVariantsRequest {

    @NotEmpty(message = "At least one attribute type is required")
    @Size(max = 3, message = "Maximum 3 attribute types allowed")
    private List<Long> attributeTypeIds;

    // Default stock for generated variants
    @Builder.Default
    private Integer defaultStock = 0;
}
