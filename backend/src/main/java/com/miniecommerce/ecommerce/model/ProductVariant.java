package com.miniecommerce.ecommerce.model;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "product_variants")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProductVariant {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @Column(unique = true, nullable = false)
    private String sku;

    @Column(nullable = false)
    private String name; // Display name, e.g., "Large / Red"

    // Absolute price - if set, overrides product base price
    @Column(name = "price")
    private Double price;

    // Price adjustment - added to base price if absolute price is null
    @Column(name = "price_adjustment")
    @Builder.Default
    private Double priceAdjustment = 0.0;

    @Column(nullable = false)
    @Builder.Default
    private Integer stock = 0;

    @Column(name = "is_active")
    @Builder.Default
    private Boolean isActive = true;

    // Relational attribute values (replaces JSON attributes)
    @Builder.Default
    @OneToMany(mappedBy = "variant", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<VariantAttributeValue> attributeValues = new ArrayList<>();

    // Variant-specific image gallery
    @Builder.Default
    @OneToMany(mappedBy = "variant", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("sortOrder ASC")
    private List<VariantImage> images = new ArrayList<>();

    @Column(name = "created_at")
    @Builder.Default
    private LocalDateTime createdAt = LocalDateTime.now();

    @Column(name = "updated_at")
    @Builder.Default
    private LocalDateTime updatedAt = LocalDateTime.now();

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }

    /**
     * Get the effective price for this variant.
     * If absolute price is set, use it. Otherwise, use base price + adjustment.
     */
    public Double getEffectivePrice() {
        if (price != null) {
            return price;
        }
        return product.getPrice() + priceAdjustment;
    }

    /**
     * Get the primary image URL for this variant.
     * Falls back to product image if no variant images exist.
     */
    public String getPrimaryImageUrl() {
        return images.stream()
                .filter(VariantImage::getIsPrimary)
                .findFirst()
                .map(VariantImage::getImageUrl)
                .orElseGet(() -> images.isEmpty() ? product.getImageUrl() : images.get(0).getImageUrl());
    }

    // Helper methods
    public void addImage(VariantImage image) {
        images.add(image);
        image.setVariant(this);
    }

    public void removeImage(VariantImage image) {
        images.remove(image);
        image.setVariant(null);
    }

    public void addAttributeValue(VariantAttributeValue attrValue) {
        attributeValues.add(attrValue);
        attrValue.setVariant(this);
    }

    public void removeAttributeValue(VariantAttributeValue attrValue) {
        attributeValues.remove(attrValue);
        attrValue.setVariant(null);
    }
}
