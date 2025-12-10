package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.CreateOrderRequest;
import com.miniecommerce.ecommerce.dto.OrderItemRequest;
import com.miniecommerce.ecommerce.dto.OrderResponse;
import com.miniecommerce.ecommerce.exception.BadRequestException;
import com.miniecommerce.ecommerce.exception.InsufficientStockException;
import com.miniecommerce.ecommerce.exception.ResourceNotFoundException;
import com.miniecommerce.ecommerce.model.*;
import com.miniecommerce.ecommerce.repository.OrderRepository;
import com.miniecommerce.ecommerce.repository.ProductRepository;
import com.miniecommerce.ecommerce.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderRepository orderRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;

    @Transactional
    public OrderResponse createOrder(Long userId, CreateOrderRequest request) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        if (request.getItems() == null || request.getItems().isEmpty()) {
            throw new BadRequestException("Order must have at least one item");
        }

        Order order = Order.builder()
                .user(user)
                .taxRate(request.getTaxRate() != null ? request.getTaxRate() : 0.0)
                .status(OrderStatus.CONFIRMED)
                .build();

        for (OrderItemRequest itemRequest : request.getItems()) {
            Product product = productRepository.findById(itemRequest.getProductId())
                    .orElseThrow(() -> new ResourceNotFoundException(
                            "Product not found with id: " + itemRequest.getProductId()));

            // Atomic stock decrement
            int updated = productRepository.decrementStock(
                    itemRequest.getProductId(),
                    itemRequest.getQuantity()
            );

            if (updated == 0) {
                throw new InsufficientStockException(
                        "Insufficient stock for product: " + product.getName() +
                                ". Available: " + product.getStock() +
                                ", Requested: " + itemRequest.getQuantity()
                );
            }

            OrderItem orderItem = OrderItem.builder()
                    .product(product)
                    .quantity(itemRequest.getQuantity())
                    .priceAtPurchase(product.getPrice())
                    .productName(product.getName())
                    .build();

            order.addItem(orderItem);
        }

        order.calculateTotals();
        Order savedOrder = orderRepository.save(order);

        return OrderResponse.fromOrder(savedOrder);
    }

    public Page<OrderResponse> getUserOrders(Long userId, Pageable pageable) {
        return orderRepository.findByUserIdOrderByCreatedAtDesc(userId, pageable)
                .map(OrderResponse::fromOrder);
    }

    public Page<OrderResponse> getAllOrders(Pageable pageable) {
        return orderRepository.findAllOrderByCreatedAtDesc(pageable)
                .map(OrderResponse::fromOrder);
    }

    public Page<OrderResponse> getOrdersByDateRange(LocalDateTime startDate, LocalDateTime endDate, Pageable pageable) {
        return orderRepository.findByCreatedAtBetween(startDate, endDate, pageable)
                .map(OrderResponse::fromOrder);
    }

    public Page<OrderResponse> getOrdersByStatusAndDateRange(OrderStatus status, LocalDateTime startDate, LocalDateTime endDate, Pageable pageable) {
        return orderRepository.findByStatusAndCreatedAtBetween(status, startDate, endDate, pageable)
                .map(OrderResponse::fromOrder);
    }

    public Page<OrderResponse> getOrdersByStatus(OrderStatus status, Pageable pageable) {
        return orderRepository.findByStatusOrderByCreatedAtDesc(status, pageable)
                .map(OrderResponse::fromOrder);
    }

    @Transactional
    public OrderResponse updateOrderStatus(Long orderId, OrderStatus newStatus, String cancellationReason) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found with id: " + orderId));

        // Validate status transition
        validateStatusTransition(order.getStatus(), newStatus);

        order.updateStatus(newStatus);

        if (newStatus == OrderStatus.CANCELLED && cancellationReason != null) {
            order.setCancellationReason(cancellationReason);
        }

        Order updatedOrder = orderRepository.save(order);
        return OrderResponse.fromOrder(updatedOrder);
    }

    private void validateStatusTransition(OrderStatus currentStatus, OrderStatus newStatus) {
        // Cannot change status of already cancelled or delivered orders (except delivered can be cancelled for refunds)
        if (currentStatus == OrderStatus.CANCELLED) {
            throw new BadRequestException("Cannot change status of a cancelled order");
        }

        // Define valid transitions
        boolean isValidTransition = switch (currentStatus) {
            case PENDING -> newStatus == OrderStatus.CONFIRMED || newStatus == OrderStatus.CANCELLED;
            case CONFIRMED -> newStatus == OrderStatus.SHIPPED || newStatus == OrderStatus.CANCELLED;
            case SHIPPED -> newStatus == OrderStatus.DELIVERED || newStatus == OrderStatus.CANCELLED;
            case DELIVERED -> newStatus == OrderStatus.CANCELLED; // For refunds/returns
            case CANCELLED -> false;
        };

        if (!isValidTransition) {
            throw new BadRequestException("Invalid status transition from " + currentStatus + " to " + newStatus);
        }
    }

    public OrderResponse getOrderById(Long orderId) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found with id: " + orderId));
        return OrderResponse.fromOrder(order);
    }
}
