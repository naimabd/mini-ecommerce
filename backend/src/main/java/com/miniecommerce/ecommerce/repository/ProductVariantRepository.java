package com.miniecommerce.ecommerce.repository;

import com.miniecommerce.ecommerce.model.ProductVariant;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ProductVariantRepository extends JpaRepository<ProductVariant, Long> {

    List<ProductVariant> findByProductId(Long productId);

    List<ProductVariant> findByProductIdAndIsActiveTrueOrderByNameAsc(Long productId);

    List<ProductVariant> findByProductIdOrderByNameAsc(Long productId);

    Optional<ProductVariant> findByIdAndProductId(Long id, Long productId);

    Optional<ProductVariant> findBySku(String sku);

    boolean existsBySku(String sku);

    @Modifying
    @Query("UPDATE ProductVariant pv SET pv.stock = pv.stock - :quantity WHERE pv.id = :variantId AND pv.stock >= :quantity")
    int decrementStock(Long variantId, Integer quantity);

    @Query("SELECT pv FROM ProductVariant pv WHERE pv.isActive = true AND pv.stock < :threshold")
    List<ProductVariant> findLowStockVariants(Integer threshold);

    @Query("SELECT SUM(pv.stock) FROM ProductVariant pv WHERE pv.product.id = :productId AND pv.isActive = true")
    Integer getTotalStockByProductId(Long productId);

    @Query("SELECT pv FROM ProductVariant pv " +
           "LEFT JOIN FETCH pv.attributeValues av " +
           "LEFT JOIN FETCH av.attributeValue " +
           "WHERE pv.product.id = :productId AND pv.isActive = true " +
           "ORDER BY pv.name")
    List<ProductVariant> findByProductIdWithAttributes(Long productId);

    @Query("SELECT pv FROM ProductVariant pv " +
           "LEFT JOIN FETCH pv.images " +
           "WHERE pv.id = :id")
    Optional<ProductVariant> findByIdWithImages(Long id);

    @Query("SELECT DISTINCT pv FROM ProductVariant pv " +
           "JOIN pv.attributeValues vav " +
           "WHERE pv.product.id = :productId " +
           "AND vav.attributeValue.id IN :attributeValueIds " +
           "AND pv.isActive = true " +
           "GROUP BY pv " +
           "HAVING COUNT(DISTINCT vav.attributeValue.id) = :attributeCount")
    List<ProductVariant> findByProductIdAndAttributeValues(Long productId, List<Long> attributeValueIds, long attributeCount);

    @Query("SELECT pv FROM ProductVariant pv WHERE pv.product.id = :productId AND pv.stock > 0 AND pv.isActive = true")
    List<ProductVariant> findInStockByProductId(Long productId);
}
