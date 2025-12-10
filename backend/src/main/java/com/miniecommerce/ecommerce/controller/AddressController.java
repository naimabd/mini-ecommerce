package com.miniecommerce.ecommerce.controller;

import com.miniecommerce.ecommerce.dto.AddressRequest;
import com.miniecommerce.ecommerce.dto.AddressResponse;
import com.miniecommerce.ecommerce.model.AddressType;
import com.miniecommerce.ecommerce.model.User;
import com.miniecommerce.ecommerce.service.AddressService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/addresses")
@RequiredArgsConstructor
public class AddressController {

    private final AddressService addressService;

    @GetMapping
    public ResponseEntity<List<AddressResponse>> getMyAddresses(
            @AuthenticationPrincipal User user) {
        return ResponseEntity.ok(addressService.getUserAddresses(user.getId()));
    }

    @GetMapping("/type/{type}")
    public ResponseEntity<List<AddressResponse>> getMyAddressesByType(
            @AuthenticationPrincipal User user,
            @PathVariable AddressType type) {
        return ResponseEntity.ok(addressService.getUserAddressesByType(user.getId(), type));
    }

    @GetMapping("/{id}")
    public ResponseEntity<AddressResponse> getAddress(
            @AuthenticationPrincipal User user,
            @PathVariable Long id) {
        return ResponseEntity.ok(addressService.getAddress(user.getId(), id));
    }

    @PostMapping
    public ResponseEntity<AddressResponse> createAddress(
            @AuthenticationPrincipal User user,
            @Valid @RequestBody AddressRequest request) {
        return ResponseEntity.ok(addressService.createAddress(user.getId(), request));
    }

    @PutMapping("/{id}")
    public ResponseEntity<AddressResponse> updateAddress(
            @AuthenticationPrincipal User user,
            @PathVariable Long id,
            @Valid @RequestBody AddressRequest request) {
        return ResponseEntity.ok(addressService.updateAddress(user.getId(), id, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteAddress(
            @AuthenticationPrincipal User user,
            @PathVariable Long id) {
        addressService.deleteAddress(user.getId(), id);
        return ResponseEntity.noContent().build();
    }

    @PutMapping("/{id}/default")
    public ResponseEntity<AddressResponse> setDefaultAddress(
            @AuthenticationPrincipal User user,
            @PathVariable Long id) {
        return ResponseEntity.ok(addressService.setDefaultAddress(user.getId(), id));
    }
}
