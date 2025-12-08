package com.miniecommerce.ecommerce.model;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "products")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Product {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String name;

    @Column(length = 1000)
    private String description;

    @Column(nullable = false)
    private Double price;

    @Column(name = "compare_at_price")
    private Double compareAtPrice;

    @Column(nullable = false)
    @Builder.Default
    private Integer stock = 0;

    @Column(name = "image_url")
    private String imageUrl;

    @Column(unique = true)
    private String sku;

    @Column(name = "is_active")
    @Builder.Default
    private Boolean isActive = true;

    @Column(name = "is_featured")
    @Builder.Default
    private Boolean isFeatured = false;

    // Category relationship
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "category_id")
    private Category category;

    // Brand relationship
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "brand_id")
    private Brand brand;

    // Multiple images
    @OneToMany(mappedBy = "product", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<ProductImage> images = new ArrayList<>();

    // Variants (size, color, etc.)
    @OneToMany(mappedBy = "product", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<ProductVariant> variants = new ArrayList<>();

    // Attribute types that apply to this product (max 3: e.g., Size, Color, Material)
    @OneToMany(mappedBy = "product", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("sortOrder ASC")
    @Builder.Default
    private List<ProductAttributeType> attributeTypes = new ArrayList<>();

    // Reviews
    @OneToMany(mappedBy = "product", cascade = CascadeType.ALL)
    @Builder.Default
    private List<Review> reviews = new ArrayList<>();

    @Column(name = "average_rating")
    @Builder.Default
    private Double averageRating = 0.0;

    @Column(name = "review_count")
    @Builder.Default
    private Integer reviewCount = 0;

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

    public void addImage(ProductImage image) {
        images.add(image);
        image.setProduct(this);
    }

    public void addVariant(ProductVariant variant) {
        variants.add(variant);
        variant.setProduct(this);
    }

    public void addAttributeType(ProductAttributeType productAttributeType) {
        if (attributeTypes.size() >= 3) {
            throw new IllegalStateException("Product can have at most 3 attribute types");
        }
        attributeTypes.add(productAttributeType);
        productAttributeType.setProduct(this);
    }

    public void removeAttributeType(ProductAttributeType productAttributeType) {
        attributeTypes.remove(productAttributeType);
        productAttributeType.setProduct(null);
    }

    /**
     * Check if this product has variants.
     */
    public boolean hasVariants() {
        return !variants.isEmpty();
    }

    public void updateRatingStats() {
        if (reviews.isEmpty()) {
            this.averageRating = 0.0;
            this.reviewCount = 0;
        } else {
            this.reviewCount = reviews.size();
            this.averageRating = reviews.stream()
                    .mapToInt(Review::getRating)
                    .average()
                    .orElse(0.0);
            this.averageRating = Math.round(this.averageRating * 10.0) / 10.0;
        }
    }

    public boolean isOnSale() {
        return compareAtPrice != null && compareAtPrice > price;
    }

    public Double getDiscountPercentage() {
        if (!isOnSale()) return 0.0;
        return (double) Math.round((1 - price / compareAtPrice) * 100);
    }

    public Integer getTotalStock() {
        if (variants.isEmpty()) {
            return stock;
        }
        return variants.stream()
                .filter(ProductVariant::getIsActive)
                .mapToInt(ProductVariant::getStock)
                .sum();
    }

    /**
     * Get the minimum effective price across all active variants.
     * Returns product price if no variants exist.
     */
    public Double getMinPrice() {
        if (variants.isEmpty()) {
            return price;
        }
        return variants.stream()
                .filter(ProductVariant::getIsActive)
                .mapToDouble(ProductVariant::getEffectivePrice)
                .min()
                .orElse(price);
    }

    /**
     * Get the maximum effective price across all active variants.
     * Returns product price if no variants exist.
     */
    public Double getMaxPrice() {
        if (variants.isEmpty()) {
            return price;
        }
        return variants.stream()
                .filter(ProductVariant::getIsActive)
                .mapToDouble(ProductVariant::getEffectivePrice)
                .max()
                .orElse(price);
    }
}
