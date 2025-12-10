package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.Coupon;
import com.miniecommerce.ecommerce.model.CouponType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CouponResponse {
    private Long id;
    private String code;
    private String description;
    private CouponType type;
    private Double value;
    private Double minOrderAmount;
    private Double maxDiscountAmount;
    private Integer maxUses;
    private Integer usedCount;
    private Integer maxUsesPerUser;
    private LocalDateTime validFrom;
    private LocalDateTime validUntil;
    private Boolean isActive;
    private Boolean isValid;
    private String displayValue;

    public static CouponResponse fromEntity(Coupon coupon) {
        String displayValue = switch (coupon.getType()) {
            case PERCENTAGE -> coupon.getValue().intValue() + "% off";
            case FIXED_AMOUNT -> "$" + String.format("%.2f", coupon.getValue()) + " off";
            case FREE_SHIPPING -> "Free shipping";
        };

        return CouponResponse.builder()
                .id(coupon.getId())
                .code(coupon.getCode())
                .description(coupon.getDescription())
                .type(coupon.getType())
                .value(coupon.getValue())
                .minOrderAmount(coupon.getMinOrderAmount())
                .maxDiscountAmount(coupon.getMaxDiscountAmount())
                .maxUses(coupon.getMaxUses())
                .usedCount(coupon.getUsedCount())
                .maxUsesPerUser(coupon.getMaxUsesPerUser())
                .validFrom(coupon.getValidFrom())
                .validUntil(coupon.getValidUntil())
                .isActive(coupon.getIsActive())
                .isValid(coupon.isValid())
                .displayValue(displayValue)
                .build();
    }
}
