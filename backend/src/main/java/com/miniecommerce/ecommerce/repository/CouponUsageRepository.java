package com.miniecommerce.ecommerce.repository;

import com.miniecommerce.ecommerce.model.CouponUsage;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CouponUsageRepository extends JpaRepository<CouponUsage, Long> {

    List<CouponUsage> findByCouponId(Long couponId);

    List<CouponUsage> findByUserId(Long userId);

    @Query("SELECT COUNT(cu) FROM CouponUsage cu WHERE cu.coupon.id = :couponId AND cu.user.id = :userId")
    long countByCouponIdAndUserId(Long couponId, Long userId);

    boolean existsByCouponIdAndOrderId(Long couponId, Long orderId);

    @Query("SELECT SUM(cu.discountAmount) FROM CouponUsage cu WHERE cu.coupon.id = :couponId")
    Double getTotalDiscountByCouponId(Long couponId);
}
