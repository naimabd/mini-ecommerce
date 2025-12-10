package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.Shipment;
import com.miniecommerce.ecommerce.model.ShipmentStatus;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ShipmentResponse {
    private Long id;
    private Long orderId;
    private ShippingMethodResponse shippingMethod;
    private AddressResponse shippingAddress;
    private String trackingNumber;
    private String carrier;
    private ShipmentStatus status;
    private LocalDateTime shippedAt;
    private LocalDateTime deliveredAt;
    private LocalDateTime estimatedDelivery;
    private LocalDateTime createdAt;

    public static ShipmentResponse fromEntity(Shipment shipment) {
        return ShipmentResponse.builder()
                .id(shipment.getId())
                .orderId(shipment.getOrder().getId())
                .shippingMethod(ShippingMethodResponse.fromEntity(shipment.getShippingMethod()))
                .shippingAddress(AddressResponse.fromEntity(shipment.getShippingAddress()))
                .trackingNumber(shipment.getTrackingNumber())
                .carrier(shipment.getCarrier())
                .status(shipment.getStatus())
                .shippedAt(shipment.getShippedAt())
                .deliveredAt(shipment.getDeliveredAt())
                .estimatedDelivery(shipment.getEstimatedDelivery())
                .createdAt(shipment.getCreatedAt())
                .build();
    }
}
