package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.ProductRequest;
import com.miniecommerce.ecommerce.dto.ProductResponse;
import com.miniecommerce.ecommerce.exception.ResourceNotFoundException;
import com.miniecommerce.ecommerce.model.Brand;
import com.miniecommerce.ecommerce.model.Category;
import com.miniecommerce.ecommerce.model.Product;
import com.miniecommerce.ecommerce.model.ProductVariant;
import com.miniecommerce.ecommerce.repository.BrandRepository;
import com.miniecommerce.ecommerce.repository.CategoryRepository;
import com.miniecommerce.ecommerce.repository.ProductRepository;
import com.miniecommerce.ecommerce.repository.ProductVariantRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class ProductService {

    private static final String DEFAULT_VARIANT_NAME = "Default";

    private final ProductRepository productRepository;
    private final CategoryRepository categoryRepository;
    private final BrandRepository brandRepository;
    private final ProductVariantRepository productVariantRepository;

    public Page<ProductResponse> getAllProducts(Pageable pageable) {
        return productRepository.findByIsActiveTrue(pageable)
                .map(ProductResponse::fromProduct);
    }

    public Page<ProductResponse> searchProducts(String query, Pageable pageable) {
        return productRepository.findByNameContainingIgnoreCaseAndIsActiveTrue(query, pageable)
                .map(ProductResponse::fromProduct);
    }

    public Page<ProductResponse> getProductsWithFilters(
            String search, Long categoryId, Long brandId, String stockStatus, Pageable pageable) {
        return productRepository.findWithFilters(search, categoryId, brandId, stockStatus, pageable)
                .map(ProductResponse::fromProduct);
    }

    @Transactional(readOnly = true)
    public ProductResponse getProductById(Long id) {
        Product product = productRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found with id: " + id));

        // Fetch variants with attributes separately to avoid MultipleBagFetchException
        List<ProductVariant> variantsWithAttributes = productVariantRepository.findByProductIdWithAttributes(id);

        return ProductResponse.fromProductWithVariants(product, variantsWithAttributes);
    }

    @Transactional
    public ProductResponse createProduct(ProductRequest request) {
        // Round price to 2 decimal places
        Double price = Math.round(request.getPrice() * 100.0) / 100.0;
        Integer stock = request.getStock() != null ? request.getStock() : 0;
        String sku = request.getSku();

        Product product = Product.builder()
                .name(request.getName())
                .description(request.getDescription())
                .price(price)
                .compareAtPrice(request.getCompareAtPrice())
                .stock(0) // Product stock is now managed via variants
                .imageUrl(request.getImageUrl())
                .sku(sku)
                .isFeatured(request.getIsFeatured() != null ? request.getIsFeatured() : false)
                .isActive(request.getIsActive() != null ? request.getIsActive() : true)
                .build();

        if (request.getCategoryId() != null) {
            Category category = categoryRepository.findById(request.getCategoryId())
                    .orElseThrow(() -> new ResourceNotFoundException("Category not found"));
            product.setCategory(category);
        }

        if (request.getBrandId() != null) {
            Brand brand = brandRepository.findById(request.getBrandId())
                    .orElseThrow(() -> new ResourceNotFoundException("Brand not found"));
            product.setBrand(brand);
        }

        Product savedProduct = productRepository.save(product);

        // Auto-create a default variant (Shopify-style: every product has at least one variant)
        String variantSku = sku != null ? sku : "SKU-" + savedProduct.getId();
        ProductVariant defaultVariant = ProductVariant.builder()
                .product(savedProduct)
                .name(DEFAULT_VARIANT_NAME)
                .sku(variantSku)
                .price(price)
                .stock(stock)
                .isActive(true)
                .build();

        productVariantRepository.save(defaultVariant);

        // Sync product's denormalized stock (equals the default variant's stock)
        savedProduct.setStock(stock);
        savedProduct = productRepository.save(savedProduct);

        return ProductResponse.fromProduct(savedProduct);
    }

    @Transactional
    public ProductResponse updateProduct(Long id, ProductRequest request) {
        Product product = productRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found with id: " + id));

        Double price = Math.round(request.getPrice() * 100.0) / 100.0;
        Integer stock = request.getStock() != null ? request.getStock() : 0;

        product.setName(request.getName());
        product.setDescription(request.getDescription());
        product.setPrice(price);
        product.setCompareAtPrice(request.getCompareAtPrice());
        product.setStock(0); // Product stock is managed via variants
        product.setImageUrl(request.getImageUrl());
        product.setSku(request.getSku());
        product.setIsFeatured(request.getIsFeatured() != null ? request.getIsFeatured() : false);
        product.setIsActive(request.getIsActive() != null ? request.getIsActive() : true);

        if (request.getCategoryId() != null) {
            Category category = categoryRepository.findById(request.getCategoryId())
                    .orElseThrow(() -> new ResourceNotFoundException("Category not found"));
            product.setCategory(category);
        } else {
            product.setCategory(null);
        }

        if (request.getBrandId() != null) {
            Brand brand = brandRepository.findById(request.getBrandId())
                    .orElseThrow(() -> new ResourceNotFoundException("Brand not found"));
            product.setBrand(brand);
        } else {
            product.setBrand(null);
        }

        // If product has only one variant named "Default", sync price/stock to it
        List<ProductVariant> variants = productVariantRepository.findByProductId(id);
        if (variants.size() == 1 && DEFAULT_VARIANT_NAME.equals(variants.get(0).getName())) {
            ProductVariant defaultVariant = variants.get(0);
            defaultVariant.setPrice(price);
            defaultVariant.setStock(stock);
            if (request.getSku() != null) {
                defaultVariant.setSku(request.getSku());
            }
            productVariantRepository.save(defaultVariant);

            // Sync product's denormalized stock
            product.setStock(stock);
        } else {
            // For products with custom variants, sync from all active variants
            int totalStock = variants.stream()
                    .filter(ProductVariant::getIsActive)
                    .mapToInt(ProductVariant::getStock)
                    .sum();
            product.setStock(totalStock);
        }

        Product savedProduct = productRepository.save(product);
        return ProductResponse.fromProduct(savedProduct);
    }

    @Transactional
    public void deleteProduct(Long id) {
        Product product = productRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found with id: " + id));

        // Soft delete
        product.setIsActive(false);
        productRepository.save(product);
    }

    private static final int LOW_STOCK_THRESHOLD = 5;

    public List<ProductResponse> getLowStockProducts() {
        // Use efficient DB query on the denormalized stock field
        return productRepository.findByStockLessThanAndIsActiveTrue(LOW_STOCK_THRESHOLD).stream()
                .map(ProductResponse::fromProduct)
                .toList();
    }

    public Page<ProductResponse> getNewProducts(Pageable pageable) {
        LocalDateTime oneWeekAgo = LocalDateTime.now().minusDays(7);
        return productRepository.findByCreatedAtAfterAndIsActiveTrue(oneWeekAgo, pageable)
                .map(ProductResponse::fromProduct);
    }

    public Page<ProductResponse> getProductsExcludingNew(Pageable pageable) {
        LocalDateTime oneWeekAgo = LocalDateTime.now().minusDays(7);
        return productRepository.findByCreatedAtBeforeAndIsActiveTrue(oneWeekAgo, pageable)
                .map(ProductResponse::fromProduct);
    }

    /**
     * Migration method: Creates default variants for existing products that have no variants.
     * This ensures all products follow the Shopify-style architecture where every product
     * has at least one variant.
     *
     * @return number of products migrated
     */
    @Transactional
    public int migrateProductsWithoutVariants() {
        List<Product> allProducts = productRepository.findAll();
        int migratedCount = 0;

        for (Product product : allProducts) {
            List<ProductVariant> existingVariants = productVariantRepository.findByProductId(product.getId());

            if (existingVariants.isEmpty()) {
                // Create default variant with product's current data
                String variantSku = product.getSku() != null ? product.getSku() : "SKU-" + product.getId();
                int variantStock = product.getStock() != null ? product.getStock() : 0;

                ProductVariant defaultVariant = ProductVariant.builder()
                        .product(product)
                        .name(DEFAULT_VARIANT_NAME)
                        .sku(variantSku)
                        .price(product.getPrice())
                        .stock(variantStock)
                        .isActive(true)
                        .build();

                productVariantRepository.save(defaultVariant);

                // Keep product stock synced (denormalized field)
                product.setStock(variantStock);
                productRepository.save(product);

                migratedCount++;
            } else {
                // Sync product stock from existing variants
                int totalStock = existingVariants.stream()
                        .filter(ProductVariant::getIsActive)
                        .mapToInt(ProductVariant::getStock)
                        .sum();

                if (!Integer.valueOf(totalStock).equals(product.getStock())) {
                    product.setStock(totalStock);
                    productRepository.save(product);
                }
            }
        }

        return migratedCount;
    }
}
