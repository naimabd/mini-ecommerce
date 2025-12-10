package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.ShipmentStatus;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ShipmentRequest {

    @NotNull(message = "Order ID is required")
    private Long orderId;

    @NotNull(message = "Shipping method ID is required")
    private Long shippingMethodId;

    @NotNull(message = "Shipping address ID is required")
    private Long shippingAddressId;

    private String trackingNumber;

    private String carrier;

    private ShipmentStatus status = ShipmentStatus.PROCESSING;
}
