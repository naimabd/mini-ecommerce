package com.miniecommerce.ecommerce.controller;

import com.miniecommerce.ecommerce.dto.*;
import com.miniecommerce.ecommerce.service.AttributeService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/attributes")
@RequiredArgsConstructor
public class AttributeController {

    private final AttributeService attributeService;

    // ============== Attribute Types ==============

    @GetMapping("/types")
    public ResponseEntity<List<AttributeTypeResponse>> getAllAttributeTypes() {
        return ResponseEntity.ok(attributeService.getAllAttributeTypes());
    }

    @GetMapping("/types/{id}")
    public ResponseEntity<AttributeTypeResponse> getAttributeType(@PathVariable Long id) {
        return ResponseEntity.ok(attributeService.getAttributeType(id));
    }

    @GetMapping("/types/name/{name}")
    public ResponseEntity<AttributeTypeResponse> getAttributeTypeByName(@PathVariable String name) {
        return ResponseEntity.ok(attributeService.getAttributeTypeByName(name));
    }

    @PostMapping("/types")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<AttributeTypeResponse> createAttributeType(
            @Valid @RequestBody AttributeTypeRequest request) {
        return ResponseEntity.ok(attributeService.createAttributeType(request));
    }

    @PutMapping("/types/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<AttributeTypeResponse> updateAttributeType(
            @PathVariable Long id,
            @Valid @RequestBody AttributeTypeRequest request) {
        return ResponseEntity.ok(attributeService.updateAttributeType(id, request));
    }

    @DeleteMapping("/types/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> deleteAttributeType(@PathVariable Long id) {
        attributeService.deleteAttributeType(id);
        return ResponseEntity.noContent().build();
    }

    // ============== Attribute Values ==============

    @GetMapping("/types/{typeId}/values")
    public ResponseEntity<List<AttributeValueResponse>> getValuesByType(@PathVariable Long typeId) {
        return ResponseEntity.ok(attributeService.getValuesByAttributeType(typeId));
    }

    @GetMapping("/values/{id}")
    public ResponseEntity<AttributeValueResponse> getAttributeValue(@PathVariable Long id) {
        return ResponseEntity.ok(attributeService.getAttributeValue(id));
    }

    @PostMapping("/values")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<AttributeValueResponse> createAttributeValue(
            @Valid @RequestBody AttributeValueRequest request) {
        return ResponseEntity.ok(attributeService.createAttributeValue(request));
    }

    @PostMapping("/types/{typeId}/values/bulk")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<AttributeValueResponse>> createAttributeValues(
            @PathVariable Long typeId,
            @Valid @RequestBody List<AttributeValueRequest> requests) {
        return ResponseEntity.ok(attributeService.createAttributeValues(typeId, requests));
    }

    @PutMapping("/values/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<AttributeValueResponse> updateAttributeValue(
            @PathVariable Long id,
            @Valid @RequestBody AttributeValueRequest request) {
        return ResponseEntity.ok(attributeService.updateAttributeValue(id, request));
    }

    @DeleteMapping("/values/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> deleteAttributeValue(@PathVariable Long id) {
        attributeService.deleteAttributeValue(id);
        return ResponseEntity.noContent().build();
    }
}
