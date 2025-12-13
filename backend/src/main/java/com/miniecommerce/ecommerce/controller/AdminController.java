package com.miniecommerce.ecommerce.controller;

import com.miniecommerce.ecommerce.dto.OrderResponse;
import com.miniecommerce.ecommerce.dto.ProductResponse;
import com.miniecommerce.ecommerce.dto.UpdateOrderStatusRequest;
import com.miniecommerce.ecommerce.model.OrderStatus;
import com.miniecommerce.ecommerce.service.OrderService;
import com.miniecommerce.ecommerce.service.ProductService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;

@RestController
@RequestMapping("/admin")
@PreAuthorize("hasRole('ADMIN')")
@RequiredArgsConstructor
public class AdminController {

    private final OrderService orderService;
    private final ProductService productService;

    @GetMapping("/orders")
    public ResponseEntity<Page<OrderResponse>> getAllOrders(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime startDate,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime endDate,
            @RequestParam(required = false) String status
    ) {
        Pageable pageable = PageRequest.of(page, size);

        OrderStatus orderStatus = null;
        if (status != null && !status.isEmpty()) {
            try {
                orderStatus = OrderStatus.valueOf(status.toUpperCase());
            } catch (IllegalArgumentException e) {
                // Invalid status, ignore and return all
            }
        }

        boolean hasDateRange = startDate != null && endDate != null;
        boolean hasStatus = orderStatus != null;

        Page<OrderResponse> orders;
        if (hasDateRange && hasStatus) {
            orders = orderService.getOrdersByStatusAndDateRange(orderStatus, startDate, endDate, pageable);
        } else if (hasDateRange) {
            orders = orderService.getOrdersByDateRange(startDate, endDate, pageable);
        } else if (hasStatus) {
            orders = orderService.getOrdersByStatus(orderStatus, pageable);
        } else {
            orders = orderService.getAllOrders(pageable);
        }

        return ResponseEntity.ok(orders);
    }

    @GetMapping("/low-stock")
    public ResponseEntity<List<ProductResponse>> getLowStockProducts() {
        List<ProductResponse> products = productService.getLowStockProducts();
        return ResponseEntity.ok(products);
    }

    @GetMapping("/orders/{orderId}")
    public ResponseEntity<OrderResponse> getOrderById(@PathVariable Long orderId) {
        OrderResponse order = orderService.getOrderById(orderId);
        return ResponseEntity.ok(order);
    }

    @PutMapping("/orders/{orderId}/status")
    public ResponseEntity<OrderResponse> updateOrderStatus(
            @PathVariable Long orderId,
            @RequestBody UpdateOrderStatusRequest request
    ) {
        OrderStatus newStatus;
        try {
            newStatus = OrderStatus.valueOf(request.getStatus().toUpperCase());
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().build();
        }

        OrderResponse updatedOrder = orderService.updateOrderStatus(
                orderId,
                newStatus,
                request.getCancellationReason()
        );
        return ResponseEntity.ok(updatedOrder);
    }
}
