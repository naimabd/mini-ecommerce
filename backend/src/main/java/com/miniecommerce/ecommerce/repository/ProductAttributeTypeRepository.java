package com.miniecommerce.ecommerce.repository;

import com.miniecommerce.ecommerce.model.ProductAttributeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProductAttributeTypeRepository extends JpaRepository<ProductAttributeType, ProductAttributeType.ProductAttributeTypeId> {

    @Query("SELECT pat FROM ProductAttributeType pat " +
           "JOIN FETCH pat.attributeType at " +
           "WHERE pat.product.id = :productId " +
           "ORDER BY pat.sortOrder")
    List<ProductAttributeType> findByProductIdWithAttributeType(Long productId);

    @Query("SELECT pat FROM ProductAttributeType pat " +
           "JOIN FETCH pat.attributeType at " +
           "LEFT JOIN FETCH at.values av " +
           "WHERE pat.product.id = :productId AND (av IS NULL OR av.isActive = true) " +
           "ORDER BY pat.sortOrder, av.sortOrder")
    List<ProductAttributeType> findByProductIdWithAttributeTypeAndValues(Long productId);

    @Modifying
    @Query("DELETE FROM ProductAttributeType pat WHERE pat.product.id = :productId")
    void deleteAllByProductId(Long productId);

    int countByProductId(Long productId);

    boolean existsByProductIdAndAttributeTypeId(Long productId, Long attributeTypeId);
}
