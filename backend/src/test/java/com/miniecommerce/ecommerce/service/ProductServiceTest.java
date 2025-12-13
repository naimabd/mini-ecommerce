package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.ProductRequest;
import com.miniecommerce.ecommerce.dto.ProductResponse;
import com.miniecommerce.ecommerce.exception.ResourceNotFoundException;
import com.miniecommerce.ecommerce.model.Product;
import com.miniecommerce.ecommerce.repository.ProductRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;

import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ProductServiceTest {

    @Mock
    private ProductRepository productRepository;

    @InjectMocks
    private ProductService productService;

    private Product testProduct;
    private ProductRequest productRequest;

    @BeforeEach
    void setUp() {
        testProduct = Product.builder()
                .id(1L)
                .name("Test Product")
                .description("Test Description")
                .price(29.99)
                .stock(50)
                .build();

        productRequest = ProductRequest.builder()
                .name("New Product")
                .description("New Description")
                .price(39.99)
                .stock(100)
                .build();
    }

    @Test
    @DisplayName("Should get all products with pagination")
    void getAllProducts_ShouldReturnPaginatedProducts() {
        Pageable pageable = PageRequest.of(0, 10);
        Page<Product> productPage = new PageImpl<>(List.of(testProduct));
        when(productRepository.findAll(pageable)).thenReturn(productPage);

        Page<ProductResponse> result = productService.getAllProducts(pageable);

        assertThat(result.getContent()).hasSize(1);
        assertThat(result.getContent().get(0).getName()).isEqualTo("Test Product");
        verify(productRepository).findAll(pageable);
    }

    @Test
    @DisplayName("Should get product by ID")
    void getProductById_ShouldReturnProduct_WhenExists() {
        when(productRepository.findById(1L)).thenReturn(Optional.of(testProduct));

        ProductResponse result = productService.getProductById(1L);

        assertThat(result.getId()).isEqualTo(1L);
        assertThat(result.getName()).isEqualTo("Test Product");
    }

    @Test
    @DisplayName("Should throw exception when product not found")
    void getProductById_ShouldThrowException_WhenNotExists() {
        when(productRepository.findById(999L)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> productService.getProductById(999L))
                .isInstanceOf(ResourceNotFoundException.class)
                .hasMessageContaining("Product not found");
    }

    @Test
    @DisplayName("Should create new product")
    void createProduct_ShouldSaveAndReturnProduct() {
        Product savedProduct = Product.builder()
                .id(2L)
                .name("New Product")
                .description("New Description")
                .price(39.99)
                .stock(100)
                .build();
        when(productRepository.save(any(Product.class))).thenReturn(savedProduct);

        ProductResponse result = productService.createProduct(productRequest);

        assertThat(result.getId()).isEqualTo(2L);
        assertThat(result.getName()).isEqualTo("New Product");
        verify(productRepository).save(any(Product.class));
    }

    @Test
    @DisplayName("Should search products by name")
    void searchProducts_ShouldReturnMatchingProducts() {
        Pageable pageable = PageRequest.of(0, 10);
        Page<Product> productPage = new PageImpl<>(List.of(testProduct));
        when(productRepository.findByNameContainingIgnoreCase("Test", pageable))
                .thenReturn(productPage);

        Page<ProductResponse> result = productService.searchProducts("Test", pageable);

        assertThat(result.getContent()).hasSize(1);
        assertThat(result.getContent().get(0).getName()).contains("Test");
    }

    @Test
    @DisplayName("Should get low stock products")
    void getLowStockProducts_ShouldReturnProductsWithLowStock() {
        testProduct.setStock(3);
        when(productRepository.findByStockLessThan(5))
                .thenReturn(List.of(testProduct));

        List<ProductResponse> result = productService.getLowStockProducts();

        assertThat(result).hasSize(1);
        assertThat(result.get(0).getStock()).isLessThan(5);
    }

    @Test
    @DisplayName("Should return empty list when no low stock products")
    void getLowStockProducts_ShouldReturnEmpty_WhenNoLowStock() {
        when(productRepository.findByStockLessThan(5))
                .thenReturn(List.of());

        List<ProductResponse> result = productService.getLowStockProducts();

        assertThat(result).isEmpty();
    }

    @Test
    @DisplayName("Should round price to 2 decimal places")
    void createProduct_ShouldRoundPrice() {
        productRequest.setPrice(39.999);
        Product savedProduct = Product.builder()
                .id(2L)
                .name("New Product")
                .price(40.0)
                .stock(100)
                .build();
        when(productRepository.save(any(Product.class))).thenReturn(savedProduct);

        productService.createProduct(productRequest);

        verify(productRepository).save(argThat(product ->
                product.getPrice() == 40.0));
    }
}
