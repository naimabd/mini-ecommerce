package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.Product;
import com.miniecommerce.ecommerce.model.ProductVariant;
import com.miniecommerce.ecommerce.model.AttributeValue;
import com.miniecommerce.ecommerce.model.VariantAttributeValue;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProductResponse {
    private Long id;
    private String name;
    private String description;
    private Double price;
    private Double compareAtPrice;
    private Double minPrice;
    private Double maxPrice;
    private Integer stock;
    private String imageUrl;
    private String sku;
    private Boolean isActive;
    private Boolean isFeatured;
    private Boolean isOnSale;
    private Double discountPercentage;
    private Long categoryId;
    private String categoryName;
    private Long brandId;
    private String brandName;
    private String brandLogoUrl;
    private Double averageRating;
    private Integer reviewCount;
    private List<ProductImageResponse> images;
    private List<ProductVariantResponse> variants;
    private List<AttributeTypeResponse> attributeTypes;
    private LocalDateTime createdAt;

    public static ProductResponse fromProduct(Product product) {
        return fromProduct(product, false);
    }

    public static ProductResponse fromProduct(Product product, boolean includeDetails) {
        ProductResponseBuilder builder = ProductResponse.builder()
                .id(product.getId())
                .name(product.getName())
                .description(product.getDescription())
                .price(product.getPrice())
                .compareAtPrice(product.getCompareAtPrice())
                .minPrice(product.getMinPrice())
                .maxPrice(product.getMaxPrice())
                .stock(product.getTotalStock())
                .imageUrl(product.getImageUrl())
                .sku(product.getSku())
                .isActive(product.getIsActive())
                .isFeatured(product.getIsFeatured())
                .isOnSale(product.isOnSale())
                .discountPercentage(product.getDiscountPercentage())
                .categoryId(product.getCategory() != null ? product.getCategory().getId() : null)
                .categoryName(product.getCategory() != null ? product.getCategory().getName() : null)
                .brandId(product.getBrand() != null ? product.getBrand().getId() : null)
                .brandName(product.getBrand() != null ? product.getBrand().getName() : null)
                .brandLogoUrl(product.getBrand() != null ? product.getBrand().getLogoUrl() : null)
                .averageRating(product.getAverageRating())
                .reviewCount(product.getReviewCount())
                .createdAt(product.getCreatedAt());

        if (includeDetails) {
            if (product.getImages() != null && !product.getImages().isEmpty()) {
                builder.images(product.getImages().stream()
                        .map(ProductImageResponse::fromEntity)
                        .collect(Collectors.toList()));
            }
            if (product.getVariants() != null && !product.getVariants().isEmpty()) {
                builder.variants(product.getVariants().stream()
                        .filter(v -> v.getIsActive())
                        .map(v -> ProductVariantResponse.fromEntity(v, true))
                        .collect(Collectors.toList()));
            }
            if (product.getAttributeTypes() != null && !product.getAttributeTypes().isEmpty()) {
                builder.attributeTypes(product.getAttributeTypes().stream()
                        .map(pat -> AttributeTypeResponse.fromEntity(pat.getAttributeType(), true))
                        .collect(Collectors.toList()));
            }
        }

        return builder.build();
    }

    /**
     * Build ProductResponse with separately-fetched variants (to avoid MultipleBagFetchException).
     */
    public static ProductResponse fromProductWithVariants(Product product, List<ProductVariant> variants) {
        ProductResponseBuilder builder = ProductResponse.builder()
                .id(product.getId())
                .name(product.getName())
                .description(product.getDescription())
                .price(product.getPrice())
                .compareAtPrice(product.getCompareAtPrice())
                .minPrice(product.getMinPrice())
                .maxPrice(product.getMaxPrice())
                .stock(product.getTotalStock())
                .imageUrl(product.getImageUrl())
                .sku(product.getSku())
                .isActive(product.getIsActive())
                .isFeatured(product.getIsFeatured())
                .isOnSale(product.isOnSale())
                .discountPercentage(product.getDiscountPercentage())
                .categoryId(product.getCategory() != null ? product.getCategory().getId() : null)
                .categoryName(product.getCategory() != null ? product.getCategory().getName() : null)
                .brandId(product.getBrand() != null ? product.getBrand().getId() : null)
                .brandName(product.getBrand() != null ? product.getBrand().getName() : null)
                .brandLogoUrl(product.getBrand() != null ? product.getBrand().getLogoUrl() : null)
                .averageRating(product.getAverageRating())
                .reviewCount(product.getReviewCount())
                .createdAt(product.getCreatedAt());

        // Use the provided variants (already fetched with attributes)
        List<ProductVariant> activeVariants = variants != null ?
                variants.stream().filter(v -> v.getIsActive()).collect(Collectors.toList()) :
                Collections.emptyList();

        if (!activeVariants.isEmpty()) {
            builder.variants(activeVariants.stream()
                    .map(v -> ProductVariantResponse.fromEntity(v, true))
                    .collect(Collectors.toList()));

            // Derive attribute types with ONLY the values used in variants
            builder.attributeTypes(deriveAttributeTypesFromVariants(activeVariants));
        }

        // Include product images if available
        if (product.getImages() != null && !product.getImages().isEmpty()) {
            builder.images(product.getImages().stream()
                    .map(ProductImageResponse::fromEntity)
                    .collect(Collectors.toList()));
        }

        return builder.build();
    }

    /**
     * Derive attribute types with only the values actually used in the variants.
     */
    private static List<AttributeTypeResponse> deriveAttributeTypesFromVariants(List<ProductVariant> variants) {
        // Group attribute values by their type
        Map<Long, List<AttributeValue>> valuesByType = new LinkedHashMap<>();

        for (ProductVariant variant : variants) {
            if (variant.getAttributeValues() != null) {
                for (VariantAttributeValue vav : variant.getAttributeValues()) {
                    AttributeValue av = vav.getAttributeValue();
                    if (av != null && av.getAttributeType() != null) {
                        Long typeId = av.getAttributeType().getId();
                        valuesByType.computeIfAbsent(typeId, k -> new ArrayList<>());
                        // Add if not already present
                        boolean exists = valuesByType.get(typeId).stream()
                                .anyMatch(existing -> existing.getId().equals(av.getId()));
                        if (!exists) {
                            valuesByType.get(typeId).add(av);
                        }
                    }
                }
            }
        }

        // Build AttributeTypeResponse with only the used values
        List<AttributeTypeResponse> result = new ArrayList<>();
        for (Map.Entry<Long, List<AttributeValue>> entry : valuesByType.entrySet()) {
            List<AttributeValue> values = entry.getValue();
            if (!values.isEmpty()) {
                // Get the type info from the first value
                var attrType = values.get(0).getAttributeType();

                // Sort values by sortOrder
                values.sort(Comparator.comparing(AttributeValue::getSortOrder));

                // Build response with only these values
                List<AttributeValueResponse> valueResponses = values.stream()
                        .map(AttributeValueResponse::fromEntity)
                        .collect(Collectors.toList());

                AttributeTypeResponse typeResponse = AttributeTypeResponse.builder()
                        .id(attrType.getId())
                        .name(attrType.getName())
                        .displayName(attrType.getDisplayName())
                        .sortOrder(attrType.getSortOrder())
                        .isActive(attrType.getIsActive())
                        .values(valueResponses)
                        .build();

                result.add(typeResponse);
            }
        }

        // Sort by sortOrder
        result.sort(Comparator.comparing(AttributeTypeResponse::getSortOrder));

        return result;
    }
}
