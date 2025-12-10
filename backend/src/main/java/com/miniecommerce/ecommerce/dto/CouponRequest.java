package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.CouponType;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CouponRequest {

    @NotBlank(message = "Coupon code is required")
    private String code;

    private String description;

    @NotNull(message = "Coupon type is required")
    private CouponType type;

    @NotNull(message = "Value is required")
    @Positive(message = "Value must be positive")
    private Double value;

    private Double minOrderAmount;

    private Double maxDiscountAmount;

    private Integer maxUses;

    private Integer maxUsesPerUser = 1;

    private LocalDateTime validFrom;

    private LocalDateTime validUntil;

    private Boolean isActive = true;
}
