package com.miniecommerce.ecommerce.controller;

import com.miniecommerce.ecommerce.dto.ShipmentRequest;
import com.miniecommerce.ecommerce.dto.ShipmentResponse;
import com.miniecommerce.ecommerce.dto.ShippingMethodRequest;
import com.miniecommerce.ecommerce.dto.ShippingMethodResponse;
import com.miniecommerce.ecommerce.model.ShipmentStatus;
import com.miniecommerce.ecommerce.service.ShippingService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/shipping")
@RequiredArgsConstructor
public class ShippingController {

    private final ShippingService shippingService;

    // Shipping Methods (Public)
    @GetMapping("/methods")
    public ResponseEntity<List<ShippingMethodResponse>> getActiveShippingMethods() {
        return ResponseEntity.ok(shippingService.getActiveShippingMethods());
    }

    @GetMapping("/methods/{id}")
    public ResponseEntity<ShippingMethodResponse> getShippingMethod(@PathVariable Long id) {
        return ResponseEntity.ok(shippingService.getShippingMethod(id));
    }

    // Shipping Methods (Admin)
    @GetMapping("/methods/all")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<ShippingMethodResponse>> getAllShippingMethods() {
        return ResponseEntity.ok(shippingService.getAllShippingMethods());
    }

    @PostMapping("/methods")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ShippingMethodResponse> createShippingMethod(
            @Valid @RequestBody ShippingMethodRequest request) {
        return ResponseEntity.ok(shippingService.createShippingMethod(request));
    }

    @PutMapping("/methods/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ShippingMethodResponse> updateShippingMethod(
            @PathVariable Long id,
            @Valid @RequestBody ShippingMethodRequest request) {
        return ResponseEntity.ok(shippingService.updateShippingMethod(id, request));
    }

    @DeleteMapping("/methods/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> deleteShippingMethod(@PathVariable Long id) {
        shippingService.deleteShippingMethod(id);
        return ResponseEntity.noContent().build();
    }

    // Shipments
    @GetMapping("/track/{trackingNumber}")
    public ResponseEntity<ShipmentResponse> trackShipment(@PathVariable String trackingNumber) {
        return ResponseEntity.ok(shippingService.getShipmentByTracking(trackingNumber));
    }

    @GetMapping("/order/{orderId}")
    public ResponseEntity<ShipmentResponse> getOrderShipment(@PathVariable Long orderId) {
        return ResponseEntity.ok(shippingService.getShipment(orderId));
    }

    // Shipments (Admin)
    @GetMapping("/shipments")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Page<ShipmentResponse>> getShipmentsByStatus(
            @RequestParam(required = false) ShipmentStatus status,
            @PageableDefault(size = 20) Pageable pageable) {
        if (status != null) {
            return ResponseEntity.ok(shippingService.getShipmentsByStatus(status, pageable));
        }
        return ResponseEntity.ok(shippingService.getShipmentsByStatus(ShipmentStatus.PROCESSING, pageable));
    }

    @PostMapping("/shipments")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ShipmentResponse> createShipment(@Valid @RequestBody ShipmentRequest request) {
        return ResponseEntity.ok(shippingService.createShipment(request));
    }

    @PutMapping("/shipments/{id}/status")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ShipmentResponse> updateShipmentStatus(
            @PathVariable Long id,
            @RequestBody Map<String, String> body) {
        ShipmentStatus status = ShipmentStatus.valueOf(body.get("status"));
        return ResponseEntity.ok(shippingService.updateShipmentStatus(id, status));
    }

    @PutMapping("/shipments/{id}/tracking")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ShipmentResponse> updateTrackingInfo(
            @PathVariable Long id,
            @RequestBody Map<String, String> body) {
        return ResponseEntity.ok(shippingService.updateTrackingInfo(
                id,
                body.get("trackingNumber"),
                body.get("carrier")
        ));
    }
}
