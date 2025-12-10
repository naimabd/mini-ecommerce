package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.VariantImage;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VariantImageResponse {
    private Long id;
    private Long variantId;
    private String imageUrl;
    private String altText;
    private Integer sortOrder;
    private Boolean isPrimary;
    private LocalDateTime createdAt;

    public static VariantImageResponse fromEntity(VariantImage image) {
        return VariantImageResponse.builder()
                .id(image.getId())
                .variantId(image.getVariant().getId())
                .imageUrl(image.getImageUrl())
                .altText(image.getAltText())
                .sortOrder(image.getSortOrder())
                .isPrimary(image.getIsPrimary())
                .createdAt(image.getCreatedAt())
                .build();
    }
}
