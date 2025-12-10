package com.miniecommerce.ecommerce.controller;

import com.miniecommerce.ecommerce.dto.*;
import com.miniecommerce.ecommerce.service.ProductVariantService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/products/{productId}/variants")
@RequiredArgsConstructor
public class ProductVariantController {

    private final ProductVariantService variantService;

    @GetMapping
    public ResponseEntity<List<ProductVariantResponse>> getVariants(@PathVariable Long productId) {
        return ResponseEntity.ok(variantService.getVariantsByProduct(productId));
    }

    @GetMapping("/{variantId}")
    public ResponseEntity<ProductVariantResponse> getVariant(
            @PathVariable Long productId,
            @PathVariable Long variantId) {
        return ResponseEntity.ok(variantService.getVariant(variantId));
    }

    @GetMapping("/sku/{sku}")
    public ResponseEntity<ProductVariantResponse> getVariantBySku(
            @PathVariable Long productId,
            @PathVariable String sku) {
        return ResponseEntity.ok(variantService.getVariantBySku(sku));
    }

    @GetMapping("/find")
    public ResponseEntity<ProductVariantResponse> findVariantByAttributes(
            @PathVariable Long productId,
            @RequestParam List<Long> attributeValueIds) {
        return ResponseEntity.ok(variantService.findVariantByAttributes(productId, attributeValueIds));
    }

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ProductVariantResponse> createVariant(
            @PathVariable Long productId,
            @Valid @RequestBody ProductVariantRequest request) {
        return ResponseEntity.ok(variantService.createVariant(productId, request));
    }

    @PostMapping("/generate")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<ProductVariantResponse>> generateVariants(
            @PathVariable Long productId,
            @Valid @RequestBody GenerateVariantsRequest request) {
        return ResponseEntity.ok(variantService.generateVariants(productId, request));
    }

    @PutMapping("/{variantId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ProductVariantResponse> updateVariant(
            @PathVariable Long productId,
            @PathVariable Long variantId,
            @Valid @RequestBody ProductVariantRequest request) {
        return ResponseEntity.ok(variantService.updateVariant(variantId, request));
    }

    @PatchMapping("/{variantId}/stock")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ProductVariantResponse> updateStock(
            @PathVariable Long productId,
            @PathVariable Long variantId,
            @RequestParam Integer quantity) {
        return ResponseEntity.ok(variantService.updateStock(variantId, quantity));
    }

    @DeleteMapping("/{variantId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> deleteVariant(
            @PathVariable Long productId,
            @PathVariable Long variantId) {
        variantService.deleteVariant(variantId);
        return ResponseEntity.noContent().build();
    }

    // ============== Variant Images ==============

    @PostMapping("/{variantId}/images")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<VariantImageResponse> addImage(
            @PathVariable Long productId,
            @PathVariable Long variantId,
            @Valid @RequestBody VariantImageRequest request) {
        return ResponseEntity.ok(variantService.addImage(variantId, request));
    }

    @DeleteMapping("/{variantId}/images/{imageId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> removeImage(
            @PathVariable Long productId,
            @PathVariable Long variantId,
            @PathVariable Long imageId) {
        variantService.removeImage(imageId);
        return ResponseEntity.noContent().build();
    }

    @PutMapping("/{variantId}/images/{imageId}/primary")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> setPrimaryImage(
            @PathVariable Long productId,
            @PathVariable Long variantId,
            @PathVariable Long imageId) {
        variantService.setPrimaryImage(variantId, imageId);
        return ResponseEntity.ok().build();
    }
}
