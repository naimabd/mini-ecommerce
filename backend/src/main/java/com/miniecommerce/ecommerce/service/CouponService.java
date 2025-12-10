package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.CouponRequest;
import com.miniecommerce.ecommerce.dto.CouponResponse;
import com.miniecommerce.ecommerce.exception.BadRequestException;
import com.miniecommerce.ecommerce.exception.ResourceNotFoundException;
import com.miniecommerce.ecommerce.model.Coupon;
import com.miniecommerce.ecommerce.model.CouponUsage;
import com.miniecommerce.ecommerce.model.Order;
import com.miniecommerce.ecommerce.model.User;
import com.miniecommerce.ecommerce.repository.CouponRepository;
import com.miniecommerce.ecommerce.repository.CouponUsageRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class CouponService {

    private final CouponRepository couponRepository;
    private final CouponUsageRepository couponUsageRepository;

    public Page<CouponResponse> getAllCoupons(Pageable pageable) {
        return couponRepository.findAll(pageable)
                .map(CouponResponse::fromEntity);
    }

    public Page<CouponResponse> getActiveCoupons(Pageable pageable) {
        return couponRepository.findByIsActiveTrue(pageable)
                .map(CouponResponse::fromEntity);
    }

    public List<CouponResponse> getValidCoupons() {
        return couponRepository.findAllValidCoupons(LocalDateTime.now())
                .stream()
                .map(CouponResponse::fromEntity)
                .collect(Collectors.toList());
    }

    public CouponResponse getCoupon(Long id) {
        Coupon coupon = couponRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Coupon not found"));
        return CouponResponse.fromEntity(coupon);
    }

    public CouponResponse validateCoupon(String code, Long userId, Double orderTotal) {
        Coupon coupon = couponRepository.findByCodeIgnoreCase(code)
                .orElseThrow(() -> new BadRequestException("Invalid coupon code"));

        if (!coupon.isValid()) {
            throw new BadRequestException("This coupon is no longer valid");
        }

        if (coupon.getMinOrderAmount() != null && orderTotal < coupon.getMinOrderAmount()) {
            throw new BadRequestException("Minimum order amount of $" +
                    String.format("%.2f", coupon.getMinOrderAmount()) + " required");
        }

        // Check user usage limit
        if (userId != null && coupon.getMaxUsesPerUser() != null) {
            long userUsageCount = couponUsageRepository.countByCouponIdAndUserId(coupon.getId(), userId);
            if (userUsageCount >= coupon.getMaxUsesPerUser()) {
                throw new BadRequestException("You have already used this coupon the maximum number of times");
            }
        }

        return CouponResponse.fromEntity(coupon);
    }

    public Double calculateDiscount(String code, Double orderTotal) {
        Coupon coupon = couponRepository.findByCodeIgnoreCase(code)
                .orElseThrow(() -> new BadRequestException("Invalid coupon code"));
        return coupon.calculateDiscount(orderTotal);
    }

    @Transactional
    public CouponResponse createCoupon(CouponRequest request) {
        if (couponRepository.existsByCodeIgnoreCase(request.getCode())) {
            throw new BadRequestException("Coupon code already exists");
        }

        Coupon coupon = Coupon.builder()
                .code(request.getCode().toUpperCase())
                .description(request.getDescription())
                .type(request.getType())
                .value(request.getValue())
                .minOrderAmount(request.getMinOrderAmount())
                .maxDiscountAmount(request.getMaxDiscountAmount())
                .maxUses(request.getMaxUses())
                .maxUsesPerUser(request.getMaxUsesPerUser())
                .validFrom(request.getValidFrom())
                .validUntil(request.getValidUntil())
                .isActive(request.getIsActive())
                .build();

        Coupon saved = couponRepository.save(coupon);
        return CouponResponse.fromEntity(saved);
    }

    @Transactional
    public CouponResponse updateCoupon(Long id, CouponRequest request) {
        Coupon coupon = couponRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Coupon not found"));

        // Check if code is being changed to an existing code
        if (!coupon.getCode().equalsIgnoreCase(request.getCode())) {
            if (couponRepository.existsByCodeIgnoreCase(request.getCode())) {
                throw new BadRequestException("Coupon code already exists");
            }
        }

        coupon.setCode(request.getCode().toUpperCase());
        coupon.setDescription(request.getDescription());
        coupon.setType(request.getType());
        coupon.setValue(request.getValue());
        coupon.setMinOrderAmount(request.getMinOrderAmount());
        coupon.setMaxDiscountAmount(request.getMaxDiscountAmount());
        coupon.setMaxUses(request.getMaxUses());
        coupon.setMaxUsesPerUser(request.getMaxUsesPerUser());
        coupon.setValidFrom(request.getValidFrom());
        coupon.setValidUntil(request.getValidUntil());
        coupon.setIsActive(request.getIsActive());

        Coupon saved = couponRepository.save(coupon);
        return CouponResponse.fromEntity(saved);
    }

    @Transactional
    public void deleteCoupon(Long id) {
        Coupon coupon = couponRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Coupon not found"));
        coupon.setIsActive(false);
        couponRepository.save(coupon);
    }

    @Transactional
    public void applyCoupon(Coupon coupon, Order order, User user, Double discountAmount) {
        couponRepository.incrementUsedCount(coupon.getId());

        CouponUsage usage = CouponUsage.builder()
                .coupon(coupon)
                .order(order)
                .user(user)
                .discountAmount(discountAmount)
                .build();

        couponUsageRepository.save(usage);
    }
}
