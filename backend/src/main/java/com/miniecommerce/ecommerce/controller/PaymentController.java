package com.miniecommerce.ecommerce.controller;

import com.miniecommerce.ecommerce.dto.PaymentRequest;
import com.miniecommerce.ecommerce.dto.PaymentResponse;
import com.miniecommerce.ecommerce.model.PaymentStatus;
import com.miniecommerce.ecommerce.model.User;
import com.miniecommerce.ecommerce.service.PaymentService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/payments")
@RequiredArgsConstructor
public class PaymentController {

    private final PaymentService paymentService;

    @GetMapping("/order/{orderId}")
    public ResponseEntity<List<PaymentResponse>> getPaymentsByOrder(@PathVariable Long orderId) {
        return ResponseEntity.ok(paymentService.getPaymentsByOrder(orderId));
    }

    @GetMapping("/my")
    public ResponseEntity<Page<PaymentResponse>> getMyPayments(
            @AuthenticationPrincipal User user,
            @PageableDefault(size = 20) Pageable pageable) {
        return ResponseEntity.ok(paymentService.getUserPayments(user.getId(), pageable));
    }

    @GetMapping("/{id}")
    public ResponseEntity<PaymentResponse> getPayment(@PathVariable Long id) {
        return ResponseEntity.ok(paymentService.getPayment(id));
    }

    @GetMapping("/transaction/{transactionId}")
    public ResponseEntity<PaymentResponse> getPaymentByTransactionId(@PathVariable String transactionId) {
        return ResponseEntity.ok(paymentService.getPaymentByTransactionId(transactionId));
    }

    @PostMapping
    public ResponseEntity<PaymentResponse> createPayment(@Valid @RequestBody PaymentRequest request) {
        return ResponseEntity.ok(paymentService.createPayment(request));
    }

    @PostMapping("/{id}/process")
    public ResponseEntity<PaymentResponse> processPayment(
            @PathVariable Long id,
            @RequestBody Map<String, String> body) {
        return ResponseEntity.ok(paymentService.processPayment(
                id,
                body.get("transactionId"),
                body.get("gatewayResponse")
        ));
    }

    @PostMapping("/{id}/complete")
    public ResponseEntity<PaymentResponse> completePayment(
            @PathVariable Long id,
            @RequestBody Map<String, String> body) {
        return ResponseEntity.ok(paymentService.completePayment(id, body.get("transactionId")));
    }

    @PostMapping("/{id}/fail")
    public ResponseEntity<PaymentResponse> failPayment(
            @PathVariable Long id,
            @RequestBody Map<String, String> body) {
        return ResponseEntity.ok(paymentService.failPayment(id, body.get("reason")));
    }

    // Admin endpoints
    @GetMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Page<PaymentResponse>> getPaymentsByStatus(
            @RequestParam(required = false) PaymentStatus status,
            @PageableDefault(size = 20) Pageable pageable) {
        if (status != null) {
            return ResponseEntity.ok(paymentService.getPaymentsByStatus(status, pageable));
        }
        return ResponseEntity.ok(paymentService.getPaymentsByStatus(PaymentStatus.PENDING, pageable));
    }

    @PostMapping("/{id}/refund")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<PaymentResponse> refundPayment(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, Double> body) {
        Double amount = body != null ? body.get("amount") : null;
        return ResponseEntity.ok(paymentService.refundPayment(id, amount));
    }

    @GetMapping("/stats/revenue")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Map<String, Object>> getRevenueStats(
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        LocalDateTime start = startDate != null
                ? LocalDateTime.parse(startDate)
                : LocalDateTime.now().minusDays(30);
        LocalDateTime end = endDate != null
                ? LocalDateTime.parse(endDate)
                : LocalDateTime.now();

        return ResponseEntity.ok(Map.of(
                "totalRevenue", paymentService.getTotalRevenue(start, end),
                "pendingPayments", paymentService.countByStatus(PaymentStatus.PENDING),
                "completedPayments", paymentService.countByStatus(PaymentStatus.COMPLETED),
                "failedPayments", paymentService.countByStatus(PaymentStatus.FAILED)
        ));
    }
}
