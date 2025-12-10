package com.miniecommerce.ecommerce.repository;

import com.miniecommerce.ecommerce.model.Cart;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface CartRepository extends JpaRepository<Cart, Long> {

    Optional<Cart> findByUserId(Long userId);

    Optional<Cart> findBySessionId(String sessionId);

    @Query("SELECT c FROM Cart c LEFT JOIN FETCH c.items WHERE c.user.id = :userId")
    Optional<Cart> findByUserIdWithItems(Long userId);

    @Query("SELECT c FROM Cart c LEFT JOIN FETCH c.items WHERE c.sessionId = :sessionId")
    Optional<Cart> findBySessionIdWithItems(String sessionId);

    @Query("SELECT c FROM Cart c WHERE c.user IS NULL AND c.updatedAt < :threshold")
    List<Cart> findAbandonedGuestCarts(LocalDateTime threshold);

    void deleteByUserId(Long userId);

    void deleteBySessionId(String sessionId);
}
