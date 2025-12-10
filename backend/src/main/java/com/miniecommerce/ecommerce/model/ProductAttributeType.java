package com.miniecommerce.ecommerce.model;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "product_attribute_types",
       uniqueConstraints = @UniqueConstraint(columnNames = {"product_id", "attribute_type_id"}))
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@IdClass(ProductAttributeType.ProductAttributeTypeId.class)
public class ProductAttributeType {

    @Id
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @Id
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "attribute_type_id", nullable = false)
    private AttributeType attributeType;

    @Builder.Default
    @Column(nullable = false)
    private Integer sortOrder = 0; // Display order of this attribute for the product

    // Composite Primary Key class
    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    @EqualsAndHashCode
    public static class ProductAttributeTypeId implements Serializable {
        private Long product;
        private Long attributeType;
    }
}
