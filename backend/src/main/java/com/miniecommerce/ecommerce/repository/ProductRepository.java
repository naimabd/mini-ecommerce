package com.miniecommerce.ecommerce.repository;

import com.miniecommerce.ecommerce.model.Product;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface ProductRepository extends JpaRepository<Product, Long> {

    @Query("SELECT DISTINCT p FROM Product p " +
           "LEFT JOIN FETCH p.category " +
           "LEFT JOIN FETCH p.brand " +
           "LEFT JOIN FETCH p.images " +
           "WHERE p.id = :id")
    Optional<Product> findByIdWithImages(@Param("id") Long id);

    @Query("SELECT DISTINCT p FROM Product p " +
           "LEFT JOIN FETCH p.variants v " +
           "LEFT JOIN FETCH v.attributeValues vav " +
           "LEFT JOIN FETCH vav.attributeValue av " +
           "LEFT JOIN FETCH av.attributeType " +
           "WHERE p.id = :id")
    Optional<Product> findByIdWithVariants(@Param("id") Long id);

    @Query("SELECT DISTINCT p FROM Product p " +
           "LEFT JOIN FETCH p.variants v " +
           "LEFT JOIN FETCH v.images " +
           "WHERE p.id = :id")
    Optional<Product> findByIdWithVariantImages(@Param("id") Long id);

    @Query("SELECT DISTINCT p FROM Product p " +
           "LEFT JOIN FETCH p.attributeTypes pat " +
           "LEFT JOIN FETCH pat.attributeType at " +
           "LEFT JOIN FETCH at.values " +
           "WHERE p.id = :id")
    Optional<Product> findByIdWithAttributeTypes(@Param("id") Long id);

    Page<Product> findByNameContainingIgnoreCase(String name, Pageable pageable);

    Page<Product> findByNameContainingIgnoreCaseAndIsActiveTrue(String name, Pageable pageable);

    Page<Product> findByIsActiveTrue(Pageable pageable);

    List<Product> findByIsActiveTrue();

    List<Product> findByStockLessThan(Integer threshold);

    List<Product> findByStockLessThanAndIsActiveTrue(Integer threshold);

    Page<Product> findByCreatedAtAfter(LocalDateTime date, Pageable pageable);

    Page<Product> findByCreatedAtBefore(LocalDateTime date, Pageable pageable);

    Page<Product> findByCreatedAtAfterAndIsActiveTrue(LocalDateTime date, Pageable pageable);

    Page<Product> findByCreatedAtBeforeAndIsActiveTrue(LocalDateTime date, Pageable pageable);

    @Modifying
    @Query("UPDATE Product p SET p.stock = p.stock - :quantity WHERE p.id = :productId AND p.stock >= :quantity")
    int decrementStock(@Param("productId") Long productId, @Param("quantity") Integer quantity);

    @Query("SELECT p FROM Product p WHERE p.isActive = true " +
           "AND (:search IS NULL OR :search = '' OR LOWER(CAST(p.name AS string)) LIKE LOWER(CONCAT('%', CAST(:search AS string), '%'))) " +
           "AND (:categoryId IS NULL OR p.category.id = :categoryId) " +
           "AND (:brandId IS NULL OR p.brand.id = :brandId) " +
           "AND (:stockStatus IS NULL OR :stockStatus = '' OR " +
           "     (:stockStatus = 'in_stock' AND p.stock > 5) OR " +
           "     (:stockStatus = 'low_stock' AND p.stock > 0 AND p.stock <= 5) OR " +
           "     (:stockStatus = 'out_of_stock' AND p.stock <= 0))")
    Page<Product> findWithFilters(
            @Param("search") String search,
            @Param("categoryId") Long categoryId,
            @Param("brandId") Long brandId,
            @Param("stockStatus") String stockStatus,
            Pageable pageable);
}
