package com.miniecommerce.ecommerce.controller;

import com.miniecommerce.ecommerce.dto.CouponRequest;
import com.miniecommerce.ecommerce.dto.CouponResponse;
import com.miniecommerce.ecommerce.model.User;
import com.miniecommerce.ecommerce.service.CouponService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/coupons")
@RequiredArgsConstructor
public class CouponController {

    private final CouponService couponService;

    @PostMapping("/validate")
    public ResponseEntity<CouponResponse> validateCoupon(
            @AuthenticationPrincipal User user,
            @RequestBody Map<String, Object> body) {
        String code = (String) body.get("code");
        Object orderTotalObj = body.get("orderTotal");
        Double orderTotal = orderTotalObj != null ? ((Number) orderTotalObj).doubleValue() : 0.0;
        Long userId = user != null ? user.getId() : null;
        return ResponseEntity.ok(couponService.validateCoupon(code, userId, orderTotal));
    }

    @PostMapping("/calculate")
    public ResponseEntity<Map<String, Double>> calculateDiscount(@RequestBody Map<String, Object> body) {
        String code = (String) body.get("code");
        Object orderTotalObj = body.get("orderTotal");
        Double orderTotal = orderTotalObj != null ? ((Number) orderTotalObj).doubleValue() : 0.0;
        Double discount = couponService.calculateDiscount(code, orderTotal);
        return ResponseEntity.ok(Map.of("discount", discount));
    }

    // Admin endpoints
    @GetMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Page<CouponResponse>> getAllCoupons(
            @PageableDefault(size = 20) Pageable pageable) {
        return ResponseEntity.ok(couponService.getAllCoupons(pageable));
    }

    @GetMapping("/active")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Page<CouponResponse>> getActiveCoupons(
            @PageableDefault(size = 20) Pageable pageable) {
        return ResponseEntity.ok(couponService.getActiveCoupons(pageable));
    }

    @GetMapping("/valid")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<CouponResponse>> getValidCoupons() {
        return ResponseEntity.ok(couponService.getValidCoupons());
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<CouponResponse> getCoupon(@PathVariable Long id) {
        return ResponseEntity.ok(couponService.getCoupon(id));
    }

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<CouponResponse> createCoupon(@Valid @RequestBody CouponRequest request) {
        return ResponseEntity.ok(couponService.createCoupon(request));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<CouponResponse> updateCoupon(
            @PathVariable Long id,
            @Valid @RequestBody CouponRequest request) {
        return ResponseEntity.ok(couponService.updateCoupon(id, request));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> deleteCoupon(@PathVariable Long id) {
        couponService.deleteCoupon(id);
        return ResponseEntity.noContent().build();
    }
}
