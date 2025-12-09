package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.BrandRequest;
import com.miniecommerce.ecommerce.dto.BrandResponse;
import com.miniecommerce.ecommerce.exception.BadRequestException;
import com.miniecommerce.ecommerce.exception.ResourceNotFoundException;
import com.miniecommerce.ecommerce.model.Brand;
import com.miniecommerce.ecommerce.repository.BrandRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class BrandService {

    private final BrandRepository brandRepository;

    public List<BrandResponse> getAllBrands() {
        return brandRepository.findByIsActiveTrueOrderByNameAsc()
                .stream()
                .map(BrandResponse::fromEntity)
                .collect(Collectors.toList());
    }

    public List<BrandResponse> searchBrands(String query) {
        return brandRepository.findByIsActiveTrueAndNameContainingIgnoreCaseOrderByNameAsc(query)
                .stream()
                .map(BrandResponse::fromEntity)
                .collect(Collectors.toList());
    }

    public BrandResponse getBrand(Long id) {
        Brand brand = brandRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Brand not found"));
        return BrandResponse.fromEntity(brand);
    }

    @Transactional
    public BrandResponse createBrand(BrandRequest request) {
        if (brandRepository.existsByNameIgnoreCase(request.getName())) {
            throw new BadRequestException("Brand with this name already exists");
        }

        Brand brand = Brand.builder()
                .name(request.getName())
                .logoUrl(request.getLogoUrl())
                .isActive(request.getIsActive())
                .build();

        Brand saved = brandRepository.save(brand);
        return BrandResponse.fromEntity(saved);
    }

    @Transactional
    public BrandResponse updateBrand(Long id, BrandRequest request) {
        Brand brand = brandRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Brand not found"));

        // Check for duplicate name if changed
        if (!brand.getName().equalsIgnoreCase(request.getName())) {
            if (brandRepository.existsByNameIgnoreCase(request.getName())) {
                throw new BadRequestException("Brand with this name already exists");
            }
        }

        brand.setName(request.getName());
        brand.setLogoUrl(request.getLogoUrl());
        brand.setIsActive(request.getIsActive());

        Brand saved = brandRepository.save(brand);
        return BrandResponse.fromEntity(saved);
    }

    @Transactional
    public void deleteBrand(Long id) {
        Brand brand = brandRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Brand not found"));

        // Soft delete - just mark as inactive
        brand.setIsActive(false);
        brandRepository.save(brand);
    }
}
