package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.ShippingMethod;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ShippingMethodResponse {
    private Long id;
    private String name;
    private String description;
    private Double price;
    private Integer estimatedDaysMin;
    private Integer estimatedDaysMax;
    private String estimatedDelivery;
    private Boolean isActive;

    public static ShippingMethodResponse fromEntity(ShippingMethod method) {
        String estimatedDelivery = null;
        if (method.getEstimatedDaysMin() != null && method.getEstimatedDaysMax() != null) {
            if (method.getEstimatedDaysMin().equals(method.getEstimatedDaysMax())) {
                estimatedDelivery = method.getEstimatedDaysMin() + " business days";
            } else {
                estimatedDelivery = method.getEstimatedDaysMin() + "-" + method.getEstimatedDaysMax() + " business days";
            }
        }

        return ShippingMethodResponse.builder()
                .id(method.getId())
                .name(method.getName())
                .description(method.getDescription())
                .price(method.getPrice())
                .estimatedDaysMin(method.getEstimatedDaysMin())
                .estimatedDaysMax(method.getEstimatedDaysMax())
                .estimatedDelivery(estimatedDelivery)
                .isActive(method.getIsActive())
                .build();
    }
}
