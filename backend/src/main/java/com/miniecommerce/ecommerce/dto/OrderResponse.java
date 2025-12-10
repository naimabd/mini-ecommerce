package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.Order;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OrderResponse {
    private Long id;
    private String orderNumber;
    private Long userId;
    private String userEmail;
    private List<OrderItemResponse> items;
    private AddressResponse shippingAddress;
    private AddressResponse billingAddress;
    private Double subtotal;
    private Double taxRate;
    private Double taxAmount;
    private Double shippingAmount;
    private Double discountAmount;
    private Double total;
    private String couponCode;
    private String status;
    private String notes;
    private Integer totalItems;
    private LocalDateTime createdAt;
    private LocalDateTime confirmedAt;
    private LocalDateTime shippedAt;
    private LocalDateTime deliveredAt;
    private LocalDateTime cancelledAt;
    private String cancellationReason;

    public static OrderResponse fromOrder(Order order) {
        return fromOrder(order, false);
    }

    public static OrderResponse fromOrder(Order order, boolean includeAddresses) {
        OrderResponseBuilder builder = OrderResponse.builder()
                .id(order.getId())
                .orderNumber(order.getOrderNumber())
                .userId(order.getUser().getId())
                .userEmail(order.getUser().getEmail())
                .items(order.getItems().stream()
                        .map(OrderItemResponse::fromOrderItem)
                        .toList())
                .subtotal(order.getSubtotal())
                .taxRate(order.getTaxRate())
                .taxAmount(order.getTaxAmount())
                .shippingAmount(order.getShippingAmount())
                .discountAmount(order.getDiscountAmount())
                .total(order.getTotal())
                .couponCode(order.getCouponCode())
                .status(order.getStatus().name())
                .notes(order.getNotes())
                .totalItems(order.getTotalItems())
                .createdAt(order.getCreatedAt())
                .confirmedAt(order.getConfirmedAt())
                .shippedAt(order.getShippedAt())
                .deliveredAt(order.getDeliveredAt())
                .cancelledAt(order.getCancelledAt())
                .cancellationReason(order.getCancellationReason());

        if (includeAddresses) {
            if (order.getShippingAddress() != null) {
                builder.shippingAddress(AddressResponse.fromEntity(order.getShippingAddress()));
            }
            if (order.getBillingAddress() != null) {
                builder.billingAddress(AddressResponse.fromEntity(order.getBillingAddress()));
            }
        }

        return builder.build();
    }
}
