package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.CategoryRequest;
import com.miniecommerce.ecommerce.dto.CategoryResponse;
import com.miniecommerce.ecommerce.exception.BadRequestException;
import com.miniecommerce.ecommerce.exception.ResourceNotFoundException;
import com.miniecommerce.ecommerce.model.Category;
import com.miniecommerce.ecommerce.repository.CategoryRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class CategoryService {

    private final CategoryRepository categoryRepository;

    public List<CategoryResponse> getAllCategories() {
        return categoryRepository.findByIsActiveTrueOrderBySortOrderAsc()
                .stream()
                .map(CategoryResponse::fromEntity)
                .collect(Collectors.toList());
    }

    public List<CategoryResponse> getRootCategories() {
        return categoryRepository.findByParentIsNullAndIsActiveTrueOrderBySortOrderAsc()
                .stream()
                .map(c -> CategoryResponse.fromEntity(c, true))
                .collect(Collectors.toList());
    }

    public List<CategoryResponse> getSubcategories(Long parentId) {
        return categoryRepository.findByParentIdAndIsActiveTrueOrderBySortOrderAsc(parentId)
                .stream()
                .map(CategoryResponse::fromEntity)
                .collect(Collectors.toList());
    }

    public CategoryResponse getCategory(Long id) {
        Category category = categoryRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Category not found"));
        return CategoryResponse.fromEntity(category, true);
    }

    public List<CategoryResponse> searchCategories(String query) {
        return categoryRepository.searchByName(query)
                .stream()
                .map(CategoryResponse::fromEntity)
                .collect(Collectors.toList());
    }

    @Transactional
    public CategoryResponse createCategory(CategoryRequest request) {
        // Check for duplicate name in same parent
        if (categoryRepository.existsByNameIgnoreCaseAndParentId(request.getName(), request.getParentId())) {
            throw new BadRequestException("Category with this name already exists");
        }

        Category category = Category.builder()
                .name(request.getName())
                .description(request.getDescription())
                .imageUrl(request.getImageUrl())
                .sortOrder(request.getSortOrder())
                .isActive(request.getIsActive())
                .build();

        if (request.getParentId() != null) {
            Category parent = categoryRepository.findById(request.getParentId())
                    .orElseThrow(() -> new ResourceNotFoundException("Parent category not found"));
            category.setParent(parent);
        }

        Category saved = categoryRepository.save(category);
        return CategoryResponse.fromEntity(saved);
    }

    @Transactional
    public CategoryResponse updateCategory(Long id, CategoryRequest request) {
        Category category = categoryRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Category not found"));

        // Check for duplicate name if changed
        if (!category.getName().equalsIgnoreCase(request.getName())) {
            Long parentId = request.getParentId() != null ? request.getParentId() :
                    (category.getParent() != null ? category.getParent().getId() : null);
            if (categoryRepository.existsByNameIgnoreCaseAndParentId(request.getName(), parentId)) {
                throw new BadRequestException("Category with this name already exists");
            }
        }

        category.setName(request.getName());
        category.setDescription(request.getDescription());
        category.setImageUrl(request.getImageUrl());
        category.setSortOrder(request.getSortOrder());
        category.setIsActive(request.getIsActive());

        if (request.getParentId() != null) {
            if (request.getParentId().equals(id)) {
                throw new BadRequestException("Category cannot be its own parent");
            }
            Category parent = categoryRepository.findById(request.getParentId())
                    .orElseThrow(() -> new ResourceNotFoundException("Parent category not found"));
            category.setParent(parent);
        } else {
            category.setParent(null);
        }

        Category saved = categoryRepository.save(category);
        return CategoryResponse.fromEntity(saved);
    }

    @Transactional
    public void deleteCategory(Long id) {
        Category category = categoryRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Category not found"));

        // Soft delete - just mark as inactive
        category.setIsActive(false);
        categoryRepository.save(category);
    }
}
