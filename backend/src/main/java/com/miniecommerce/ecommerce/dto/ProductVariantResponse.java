package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.ProductVariant;
import com.miniecommerce.ecommerce.model.VariantAttributeValue;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProductVariantResponse {
    private Long id;
    private Long productId;
    private String sku;
    private String name;
    private Double price;
    private Double priceAdjustment;
    private Double effectivePrice;
    private Integer stock;
    private Boolean isActive;
    private String primaryImageUrl;
    private List<AttributeValueResponse> attributes;
    private List<VariantImageResponse> images;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public static ProductVariantResponse fromEntity(ProductVariant variant) {
        return fromEntity(variant, false);
    }

    public static ProductVariantResponse fromEntity(ProductVariant variant, boolean includeImages) {
        ProductVariantResponseBuilder builder = ProductVariantResponse.builder()
                .id(variant.getId())
                .productId(variant.getProduct().getId())
                .sku(variant.getSku())
                .name(variant.getName())
                .price(variant.getPrice())
                .priceAdjustment(variant.getPriceAdjustment())
                .effectivePrice(variant.getEffectivePrice())
                .stock(variant.getStock())
                .isActive(variant.getIsActive())
                .primaryImageUrl(variant.getPrimaryImageUrl())
                .createdAt(variant.getCreatedAt())
                .updatedAt(variant.getUpdatedAt());

        // Map attribute values
        if (variant.getAttributeValues() != null && !variant.getAttributeValues().isEmpty()) {
            builder.attributes(variant.getAttributeValues().stream()
                    .map(VariantAttributeValue::getAttributeValue)
                    .map(AttributeValueResponse::fromEntity)
                    .collect(Collectors.toList()));
        }

        // Map images if requested
        if (includeImages && variant.getImages() != null && !variant.getImages().isEmpty()) {
            builder.images(variant.getImages().stream()
                    .map(VariantImageResponse::fromEntity)
                    .collect(Collectors.toList()));
        }

        return builder.build();
    }
}
