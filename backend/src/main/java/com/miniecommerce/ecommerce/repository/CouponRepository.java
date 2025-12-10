package com.miniecommerce.ecommerce.repository;

import com.miniecommerce.ecommerce.model.Coupon;
import com.miniecommerce.ecommerce.model.CouponType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface CouponRepository extends JpaRepository<Coupon, Long> {

    Optional<Coupon> findByCodeIgnoreCase(String code);

    boolean existsByCodeIgnoreCase(String code);

    Page<Coupon> findByIsActiveTrue(Pageable pageable);

    List<Coupon> findByType(CouponType type);

    @Query("SELECT c FROM Coupon c WHERE c.isActive = true AND " +
           "(c.validFrom IS NULL OR c.validFrom <= :now) AND " +
           "(c.validUntil IS NULL OR c.validUntil >= :now) AND " +
           "(c.maxUses IS NULL OR c.usedCount < c.maxUses)")
    List<Coupon> findAllValidCoupons(LocalDateTime now);

    @Modifying
    @Query("UPDATE Coupon c SET c.usedCount = c.usedCount + 1 WHERE c.id = :couponId")
    void incrementUsedCount(Long couponId);

    @Query("SELECT c FROM Coupon c WHERE c.validUntil < :now AND c.isActive = true")
    List<Coupon> findExpiredActiveCoupons(LocalDateTime now);
}
