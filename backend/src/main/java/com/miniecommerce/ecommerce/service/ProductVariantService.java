package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.*;
import com.miniecommerce.ecommerce.exception.BadRequestException;
import com.miniecommerce.ecommerce.exception.ResourceNotFoundException;
import com.miniecommerce.ecommerce.model.*;
import com.miniecommerce.ecommerce.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ProductVariantService {

    private final ProductRepository productRepository;
    private final ProductVariantRepository variantRepository;
    private final AttributeTypeRepository attributeTypeRepository;
    private final AttributeValueRepository attributeValueRepository;
    private final VariantImageRepository variantImageRepository;
    private final VariantAttributeValueRepository variantAttributeValueRepository;
    private final ProductAttributeTypeRepository productAttributeTypeRepository;

    // ============== Variant CRUD ==============

    public List<ProductVariantResponse> getVariantsByProduct(Long productId) {
        return variantRepository.findByProductIdWithAttributes(productId)
                .stream()
                .map(v -> ProductVariantResponse.fromEntity(v, false))
                .collect(Collectors.toList());
    }

    public ProductVariantResponse getVariant(Long variantId) {
        ProductVariant variant = variantRepository.findByIdWithImages(variantId)
                .orElseThrow(() -> new ResourceNotFoundException("Variant not found"));
        return ProductVariantResponse.fromEntity(variant, true);
    }

    public ProductVariantResponse getVariantBySku(String sku) {
        ProductVariant variant = variantRepository.findBySku(sku)
                .orElseThrow(() -> new ResourceNotFoundException("Variant not found with SKU: " + sku));
        return ProductVariantResponse.fromEntity(variant, true);
    }

    @Transactional
    public ProductVariantResponse createVariant(Long productId, ProductVariantRequest request) {
        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found"));

        // Validate SKU uniqueness
        String sku = request.getSku();
        if (sku == null || sku.isBlank()) {
            sku = generateSku(product, request.getAttributeValueIds());
        }
        if (variantRepository.existsBySku(sku)) {
            throw new BadRequestException("SKU '" + sku + "' already exists");
        }

        ProductVariant variant = ProductVariant.builder()
                .product(product)
                .sku(sku)
                .name(request.getName())
                .price(request.getPrice())
                .priceAdjustment(request.getPriceAdjustment())
                .stock(request.getStock())
                .isActive(request.getIsActive())
                .build();

        variant = variantRepository.save(variant);

        // Add attribute values
        if (request.getAttributeValueIds() != null && !request.getAttributeValueIds().isEmpty()) {
            addAttributeValuesToVariant(variant, request.getAttributeValueIds());
            // Auto-sync product's attribute types from variant attributes
            syncProductAttributeTypes(product, request.getAttributeValueIds());
        }

        // Add images
        if (request.getImages() != null && !request.getImages().isEmpty()) {
            addImagesToVariant(variant, request.getImages());
        }

        // Sync product's denormalized stock
        syncProductStockById(productId);

        return ProductVariantResponse.fromEntity(variant, true);
    }

    @Transactional
    public ProductVariantResponse updateVariant(Long variantId, ProductVariantRequest request) {
        ProductVariant variant = variantRepository.findById(variantId)
                .orElseThrow(() -> new ResourceNotFoundException("Variant not found"));

        // Validate SKU uniqueness if changed
        if (request.getSku() != null && !request.getSku().equals(variant.getSku())) {
            if (variantRepository.existsBySku(request.getSku())) {
                throw new BadRequestException("SKU '" + request.getSku() + "' already exists");
            }
            variant.setSku(request.getSku());
        }

        variant.setName(request.getName());
        variant.setPrice(request.getPrice());
        variant.setPriceAdjustment(request.getPriceAdjustment());
        variant.setStock(request.getStock());
        variant.setIsActive(request.getIsActive());

        // Update attribute values if provided
        if (request.getAttributeValueIds() != null) {
            variantAttributeValueRepository.deleteAllByVariantId(variantId);
            variant.getAttributeValues().clear();
            if (!request.getAttributeValueIds().isEmpty()) {
                addAttributeValuesToVariant(variant, request.getAttributeValueIds());
            }
        }

        // Update images if provided
        if (request.getImages() != null) {
            // Delete existing images
            variantImageRepository.deleteAllByVariantId(variantId);
            variant.getImages().clear();

            // Add new images
            if (!request.getImages().isEmpty()) {
                addImagesToVariant(variant, request.getImages());
            }
        }

        variant = variantRepository.save(variant);

        // Sync product's denormalized stock
        syncProductStockById(variant.getProduct().getId());

        return ProductVariantResponse.fromEntity(variant, true);
    }

    @Transactional
    public void deleteVariant(Long variantId) {
        ProductVariant variant = variantRepository.findById(variantId)
                .orElseThrow(() -> new ResourceNotFoundException("Variant not found"));

        Long productId = variant.getProduct().getId();

        // Soft delete
        variant.setIsActive(false);
        variantRepository.save(variant);

        // Sync product's denormalized stock
        syncProductStockById(productId);
    }

    @Transactional
    public void hardDeleteVariant(Long variantId) {
        ProductVariant variant = variantRepository.findById(variantId)
                .orElseThrow(() -> new ResourceNotFoundException("Variant not found"));

        Long productId = variant.getProduct().getId();

        variantRepository.delete(variant);

        // Sync product's denormalized stock
        syncProductStockById(productId);
    }

    // ============== Stock Management ==============

    @Transactional
    public ProductVariantResponse updateStock(Long variantId, Integer quantity) {
        ProductVariant variant = variantRepository.findById(variantId)
                .orElseThrow(() -> new ResourceNotFoundException("Variant not found"));

        variant.setStock(quantity);
        variant = variantRepository.save(variant);

        // Sync product's denormalized stock
        syncProductStockById(variant.getProduct().getId());

        return ProductVariantResponse.fromEntity(variant, false);
    }

    @Transactional
    public boolean decrementStock(Long variantId, Integer quantity) {
        ProductVariant variant = variantRepository.findById(variantId)
                .orElseThrow(() -> new ResourceNotFoundException("Variant not found"));

        Long productId = variant.getProduct().getId();

        int updated = variantRepository.decrementStock(variantId, quantity);

        if (updated > 0) {
            // Sync product's denormalized stock
            syncProductStockById(productId);
        }

        return updated > 0;
    }

    public boolean hasStock(Long variantId, Integer quantity) {
        ProductVariant variant = variantRepository.findById(variantId)
                .orElseThrow(() -> new ResourceNotFoundException("Variant not found"));
        return variant.getStock() >= quantity;
    }

    // ============== Variant Generation ==============

    @Transactional
    public List<ProductVariantResponse> generateVariants(Long productId, GenerateVariantsRequest request) {
        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found"));

        // Validate max 3 attribute types
        if (request.getAttributeTypeIds().size() > 3) {
            throw new BadRequestException("Maximum 3 attribute types allowed per product");
        }

        // Get attribute types with their values
        List<AttributeType> attributeTypes = new ArrayList<>();
        for (Long attrTypeId : request.getAttributeTypeIds()) {
            AttributeType attrType = attributeTypeRepository.findByIdWithActiveValues(attrTypeId)
                    .orElseThrow(() -> new ResourceNotFoundException("Attribute type not found: " + attrTypeId));
            attributeTypes.add(attrType);
        }

        // Set product attribute types
        productAttributeTypeRepository.deleteAllByProductId(productId);
        product.getAttributeTypes().clear();
        int sortOrder = 0;
        for (AttributeType attrType : attributeTypes) {
            ProductAttributeType pat = ProductAttributeType.builder()
                    .product(product)
                    .attributeType(attrType)
                    .sortOrder(sortOrder++)
                    .build();
            product.addAttributeType(pat);
        }
        productRepository.save(product);

        // Generate all combinations
        List<List<AttributeValue>> valueLists = attributeTypes.stream()
                .map(at -> at.getValues().stream()
                        .filter(AttributeValue::getIsActive)
                        .collect(Collectors.toList()))
                .collect(Collectors.toList());

        List<List<AttributeValue>> combinations = generateCombinations(valueLists);

        // Create variants for each combination
        List<ProductVariantResponse> createdVariants = new ArrayList<>();
        for (List<AttributeValue> combination : combinations) {
            String variantName = combination.stream()
                    .map(AttributeValue::getDisplayValue)
                    .collect(Collectors.joining(" / "));

            List<Long> valueIds = combination.stream()
                    .map(AttributeValue::getId)
                    .collect(Collectors.toList());

            String sku = generateSku(product, valueIds);

            // Skip if variant with this SKU already exists
            if (variantRepository.existsBySku(sku)) {
                continue;
            }

            ProductVariantRequest variantRequest = ProductVariantRequest.builder()
                    .sku(sku)
                    .name(variantName)
                    .price(null)  // Use base price
                    .priceAdjustment(0.0)
                    .stock(request.getDefaultStock() != null ? request.getDefaultStock() : 0)
                    .isActive(true)
                    .attributeValueIds(valueIds)
                    .build();

            createdVariants.add(createVariant(productId, variantRequest));
        }

        return createdVariants;
    }

    // ============== Image Management ==============

    @Transactional
    public VariantImageResponse addImage(Long variantId, VariantImageRequest request) {
        ProductVariant variant = variantRepository.findById(variantId)
                .orElseThrow(() -> new ResourceNotFoundException("Variant not found"));

        // If this is set as primary, clear existing primary
        if (Boolean.TRUE.equals(request.getIsPrimary())) {
            variantImageRepository.clearPrimaryForVariant(variantId);
        }

        VariantImage image = VariantImage.builder()
                .variant(variant)
                .imageUrl(request.getImageUrl())
                .altText(request.getAltText())
                .sortOrder(request.getSortOrder())
                .isPrimary(request.getIsPrimary())
                .build();

        image = variantImageRepository.save(image);
        return VariantImageResponse.fromEntity(image);
    }

    @Transactional
    public void removeImage(Long imageId) {
        VariantImage image = variantImageRepository.findById(imageId)
                .orElseThrow(() -> new ResourceNotFoundException("Image not found"));
        variantImageRepository.delete(image);
    }

    @Transactional
    public void setPrimaryImage(Long variantId, Long imageId) {
        VariantImage image = variantImageRepository.findById(imageId)
                .orElseThrow(() -> new ResourceNotFoundException("Image not found"));

        if (!image.getVariant().getId().equals(variantId)) {
            throw new BadRequestException("Image does not belong to this variant");
        }

        variantImageRepository.clearPrimaryForVariant(variantId);
        image.setIsPrimary(true);
        variantImageRepository.save(image);
    }

    // ============== Find Variant by Attributes ==============

    public ProductVariantResponse findVariantByAttributes(Long productId, List<Long> attributeValueIds) {
        if (attributeValueIds == null || attributeValueIds.isEmpty()) {
            throw new BadRequestException("Attribute values required");
        }

        List<ProductVariant> variants = variantRepository.findByProductIdAndAttributeValues(
                productId, attributeValueIds, attributeValueIds.size());

        if (variants.isEmpty()) {
            throw new ResourceNotFoundException("No variant found with the specified attributes");
        }

        return ProductVariantResponse.fromEntity(variants.get(0), true);
    }

    // ============== Helper Methods ==============

    private void addAttributeValuesToVariant(ProductVariant variant, List<Long> attributeValueIds) {
        List<AttributeValue> attributeValues = attributeValueRepository.findAllByIdsAndActive(attributeValueIds);

        for (AttributeValue attrValue : attributeValues) {
            VariantAttributeValue vav = VariantAttributeValue.builder()
                    .variant(variant)
                    .attributeValue(attrValue)
                    .build();
            variant.addAttributeValue(vav);
        }
    }

    private void addImagesToVariant(ProductVariant variant, List<VariantImageRequest> imageRequests) {
        boolean hasPrimary = false;
        int sortOrder = 0;

        for (VariantImageRequest imgRequest : imageRequests) {
            VariantImage image = VariantImage.builder()
                    .variant(variant)
                    .imageUrl(imgRequest.getImageUrl())
                    .altText(imgRequest.getAltText())
                    .sortOrder(imgRequest.getSortOrder() != null ? imgRequest.getSortOrder() : sortOrder++)
                    .isPrimary(imgRequest.getIsPrimary() != null && imgRequest.getIsPrimary() && !hasPrimary)
                    .build();

            if (Boolean.TRUE.equals(image.getIsPrimary())) {
                hasPrimary = true;
            }

            variant.addImage(image);
        }

        // Set first image as primary if none specified
        if (!hasPrimary && !variant.getImages().isEmpty()) {
            variant.getImages().get(0).setIsPrimary(true);
        }
    }

    /**
     * Sync product's denormalized stock field with sum of active variant stocks.
     * This enables efficient low-stock queries without joining/aggregating variants.
     */
    private void syncProductStock(Product product) {
        int totalStock = product.getVariants().stream()
                .filter(ProductVariant::getIsActive)
                .mapToInt(ProductVariant::getStock)
                .sum();
        product.setStock(totalStock);
        productRepository.save(product);
    }

    /**
     * Sync product stock by product ID (fetches product with variants).
     */
    private void syncProductStockById(Long productId) {
        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found"));
        // Reload variants to get fresh data
        List<ProductVariant> variants = variantRepository.findByProductId(productId);
        int totalStock = variants.stream()
                .filter(ProductVariant::getIsActive)
                .mapToInt(ProductVariant::getStock)
                .sum();
        product.setStock(totalStock);
        productRepository.save(product);
    }

    private String generateSku(Product product, List<Long> attributeValueIds) {
        StringBuilder sku = new StringBuilder();

        // Start with product SKU or ID
        if (product.getSku() != null && !product.getSku().isBlank()) {
            sku.append(product.getSku());
        } else {
            sku.append("P").append(product.getId());
        }

        // Append attribute value codes
        if (attributeValueIds != null && !attributeValueIds.isEmpty()) {
            List<AttributeValue> values = attributeValueRepository.findAllByIdsAndActive(attributeValueIds);
            for (AttributeValue av : values) {
                sku.append("-").append(av.getValue().toUpperCase().substring(0, Math.min(3, av.getValue().length())));
            }
        }

        return sku.toString();
    }

    /**
     * Auto-sync product's attribute types from variant attribute values.
     * This ensures the product knows which attribute types are used for variant selection UI.
     */
    private void syncProductAttributeTypes(Product product, List<Long> attributeValueIds) {
        if (attributeValueIds == null || attributeValueIds.isEmpty()) {
            return;
        }

        // Get attribute values with their types
        List<AttributeValue> attributeValues = attributeValueRepository.findAllByIdsAndActive(attributeValueIds);

        // Extract unique attribute types from the values
        Set<Long> newTypeIds = attributeValues.stream()
                .map(av -> av.getAttributeType().getId())
                .collect(Collectors.toSet());

        // Get existing attribute type IDs for this product
        Set<Long> existingTypeIds = product.getAttributeTypes().stream()
                .map(pat -> pat.getAttributeType().getId())
                .collect(Collectors.toSet());

        // Check if we need to add any new attribute types
        boolean needsUpdate = false;
        for (Long typeId : newTypeIds) {
            if (!existingTypeIds.contains(typeId)) {
                needsUpdate = true;
                break;
            }
        }

        if (needsUpdate) {
            // Merge: keep existing + add new ones
            Set<Long> allTypeIds = new HashSet<>(existingTypeIds);
            allTypeIds.addAll(newTypeIds);

            // Clear and rebuild
            productAttributeTypeRepository.deleteAllByProductId(product.getId());
            product.getAttributeTypes().clear();

            int sortOrder = 0;
            for (Long typeId : allTypeIds) {
                AttributeType attrType = attributeTypeRepository.findById(typeId)
                        .orElse(null);
                if (attrType != null) {
                    ProductAttributeType pat = ProductAttributeType.builder()
                            .product(product)
                            .attributeType(attrType)
                            .sortOrder(sortOrder++)
                            .build();
                    product.addAttributeType(pat);
                }
            }
            productRepository.save(product);
        }
    }

    private List<List<AttributeValue>> generateCombinations(List<List<AttributeValue>> valueLists) {
        List<List<AttributeValue>> result = new ArrayList<>();

        if (valueLists.isEmpty()) {
            return result;
        }

        // Start with first list
        for (AttributeValue value : valueLists.get(0)) {
            List<AttributeValue> combination = new ArrayList<>();
            combination.add(value);
            result.add(combination);
        }

        // Combine with remaining lists
        for (int i = 1; i < valueLists.size(); i++) {
            List<List<AttributeValue>> newResult = new ArrayList<>();
            List<AttributeValue> currentValues = valueLists.get(i);

            for (List<AttributeValue> existing : result) {
                for (AttributeValue value : currentValues) {
                    List<AttributeValue> newCombination = new ArrayList<>(existing);
                    newCombination.add(value);
                    newResult.add(newCombination);
                }
            }

            result = newResult;
        }

        return result;
    }
}
