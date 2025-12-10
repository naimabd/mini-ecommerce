package com.miniecommerce.ecommerce.controller;

import com.miniecommerce.ecommerce.dto.WishlistItemResponse;
import com.miniecommerce.ecommerce.model.User;
import com.miniecommerce.ecommerce.service.WishlistService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/wishlist")
@RequiredArgsConstructor
public class WishlistController {

    private final WishlistService wishlistService;

    @GetMapping
    public ResponseEntity<Page<WishlistItemResponse>> getWishlist(
            @AuthenticationPrincipal User user,
            @PageableDefault(size = 20) Pageable pageable) {
        return ResponseEntity.ok(wishlistService.getUserWishlist(user.getId(), pageable));
    }

    @GetMapping("/ids")
    public ResponseEntity<List<Long>> getWishlistProductIds(@AuthenticationPrincipal User user) {
        return ResponseEntity.ok(wishlistService.getUserWishlistProductIds(user.getId()));
    }

    @GetMapping("/count")
    public ResponseEntity<Map<String, Long>> getWishlistCount(@AuthenticationPrincipal User user) {
        return ResponseEntity.ok(Map.of("count", wishlistService.getWishlistCount(user.getId())));
    }

    @GetMapping("/check/{productId}")
    public ResponseEntity<Map<String, Boolean>> isInWishlist(
            @AuthenticationPrincipal User user,
            @PathVariable Long productId) {
        return ResponseEntity.ok(Map.of("inWishlist", wishlistService.isInWishlist(user.getId(), productId)));
    }

    @PostMapping("/{productId}")
    public ResponseEntity<WishlistItemResponse> addToWishlist(
            @AuthenticationPrincipal User user,
            @PathVariable Long productId) {
        return ResponseEntity.ok(wishlistService.addToWishlist(user.getId(), productId));
    }

    @DeleteMapping("/{productId}")
    public ResponseEntity<Void> removeFromWishlist(
            @AuthenticationPrincipal User user,
            @PathVariable Long productId) {
        wishlistService.removeFromWishlist(user.getId(), productId);
        return ResponseEntity.noContent().build();
    }

    @DeleteMapping
    public ResponseEntity<Void> clearWishlist(@AuthenticationPrincipal User user) {
        wishlistService.clearWishlist(user.getId());
        return ResponseEntity.noContent().build();
    }
}
