package com.miniecommerce.ecommerce.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProductVariantRequest {

    private String sku;

    @NotBlank(message = "Variant name is required")
    private String name;

    // Absolute price - if set, overrides product base price
    private Double price;

    // Price adjustment - added to base price if absolute price is null
    @Builder.Default
    private Double priceAdjustment = 0.0;

    @Min(value = 0, message = "Stock cannot be negative")
    @Builder.Default
    private Integer stock = 0;

    @Builder.Default
    private Boolean isActive = true;

    // List of attribute value IDs that define this variant
    private List<Long> attributeValueIds;

    // Images for this variant
    private List<VariantImageRequest> images;
}
