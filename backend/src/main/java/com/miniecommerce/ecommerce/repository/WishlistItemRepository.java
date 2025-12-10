package com.miniecommerce.ecommerce.repository;

import com.miniecommerce.ecommerce.model.WishlistItem;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface WishlistItemRepository extends JpaRepository<WishlistItem, Long> {

    Page<WishlistItem> findByUserIdOrderByAddedAtDesc(Long userId, Pageable pageable);

    List<WishlistItem> findByUserIdOrderByAddedAtDesc(Long userId);

    Optional<WishlistItem> findByUserIdAndProductId(Long userId, Long productId);

    boolean existsByUserIdAndProductId(Long userId, Long productId);

    void deleteByUserIdAndProductId(Long userId, Long productId);

    long countByUserId(Long userId);

    @Query("SELECT wi.product.id FROM WishlistItem wi WHERE wi.user.id = :userId")
    List<Long> findProductIdsByUserId(Long userId);

    @Query("SELECT COUNT(wi) FROM WishlistItem wi WHERE wi.product.id = :productId")
    long countByProductId(Long productId);
}
