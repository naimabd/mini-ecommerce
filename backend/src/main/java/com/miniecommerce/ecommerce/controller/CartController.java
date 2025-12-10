package com.miniecommerce.ecommerce.controller;

import com.miniecommerce.ecommerce.dto.CartItemRequest;
import com.miniecommerce.ecommerce.dto.CartResponse;
import com.miniecommerce.ecommerce.model.User;
import com.miniecommerce.ecommerce.service.CartService;
import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/cart")
@RequiredArgsConstructor
public class CartController {

    private final CartService cartService;

    @GetMapping
    public ResponseEntity<CartResponse> getCart(
            @AuthenticationPrincipal User user,
            HttpSession session) {
        if (user != null) {
            return ResponseEntity.ok(cartService.getCart(user.getId()));
        } else {
            return ResponseEntity.ok(cartService.getGuestCart(session.getId()));
        }
    }

    @PostMapping("/items")
    public ResponseEntity<CartResponse> addToCart(
            @AuthenticationPrincipal User user,
            HttpSession session,
            @Valid @RequestBody CartItemRequest request) {
        if (user != null) {
            return ResponseEntity.ok(cartService.addToCart(user.getId(), request));
        } else {
            return ResponseEntity.ok(cartService.addToGuestCart(session.getId(), request));
        }
    }

    @PutMapping("/items/{itemId}")
    public ResponseEntity<CartResponse> updateCartItem(
            @AuthenticationPrincipal User user,
            HttpSession session,
            @PathVariable Long itemId,
            @RequestBody Map<String, Integer> body) {
        Integer quantity = body.get("quantity");
        if (user != null) {
            return ResponseEntity.ok(cartService.updateCartItem(user.getId(), itemId, quantity));
        } else {
            return ResponseEntity.ok(cartService.updateGuestCartItem(session.getId(), itemId, quantity));
        }
    }

    @DeleteMapping("/items/{itemId}")
    public ResponseEntity<CartResponse> removeFromCart(
            @AuthenticationPrincipal User user,
            HttpSession session,
            @PathVariable Long itemId) {
        if (user != null) {
            return ResponseEntity.ok(cartService.removeFromCart(user.getId(), itemId));
        } else {
            return ResponseEntity.ok(cartService.removeFromGuestCart(session.getId(), itemId));
        }
    }

    @DeleteMapping
    public ResponseEntity<Void> clearCart(
            @AuthenticationPrincipal User user,
            HttpSession session) {
        if (user != null) {
            cartService.clearCart(user.getId());
        } else {
            cartService.clearGuestCart(session.getId());
        }
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/merge")
    public ResponseEntity<CartResponse> mergeCart(
            @AuthenticationPrincipal User user,
            HttpSession session) {
        if (user == null) {
            return ResponseEntity.badRequest().build();
        }
        return ResponseEntity.ok(cartService.mergeGuestCart(user.getId(), session.getId()));
    }
}
