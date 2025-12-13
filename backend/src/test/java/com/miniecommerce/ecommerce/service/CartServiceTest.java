package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.CartItemRequest;
import com.miniecommerce.ecommerce.dto.CartResponse;
import com.miniecommerce.ecommerce.exception.BadRequestException;
import com.miniecommerce.ecommerce.exception.ResourceNotFoundException;
import com.miniecommerce.ecommerce.model.*;
import com.miniecommerce.ecommerce.repository.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class CartServiceTest {

    @Mock
    private CartRepository cartRepository;

    @Mock
    private CartItemRepository cartItemRepository;

    @Mock
    private ProductRepository productRepository;

    @Mock
    private ProductVariantRepository productVariantRepository;

    @Mock
    private UserRepository userRepository;

    @InjectMocks
    private CartService cartService;

    private User testUser;
    private Product testProduct;
    private Cart testCart;
    private CartItem testCartItem;

    @BeforeEach
    void setUp() {
        testUser = User.builder()
                .id(1L)
                .email("test@example.com")
                .password("password")
                .role(Role.USER)
                .build();

        testProduct = Product.builder()
                .id(1L)
                .name("Test Product")
                .price(29.99)
                .stock(50)
                .imageUrl("http://example.com/image.jpg")
                .build();

        testCart = Cart.builder()
                .id(1L)
                .user(testUser)
                .items(new ArrayList<>())
                .build();

        testCartItem = CartItem.builder()
                .id(1L)
                .cart(testCart)
                .product(testProduct)
                .quantity(2)
                .build();
    }

    @Test
    @DisplayName("Should get cart for user")
    void getCart_ShouldReturnUserCart() {
        when(cartRepository.findByUserIdWithItems(1L)).thenReturn(Optional.of(testCart));

        CartResponse result = cartService.getCart(1L);

        assertThat(result.getId()).isEqualTo(1L);
        verify(cartRepository).findByUserIdWithItems(1L);
    }

    @Test
    @DisplayName("Should create new cart if not exists for user")
    void getCart_ShouldCreateNewCart_WhenNotExists() {
        when(cartRepository.findByUserIdWithItems(1L)).thenReturn(Optional.empty());
        when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
        when(cartRepository.save(any(Cart.class))).thenReturn(testCart);

        CartResponse result = cartService.getCart(1L);

        assertThat(result).isNotNull();
        verify(cartRepository).save(any(Cart.class));
    }

    @Test
    @DisplayName("Should get guest cart by session ID")
    void getGuestCart_ShouldReturnGuestCart() {
        String sessionId = "session123";
        Cart guestCart = Cart.builder()
                .id(2L)
                .sessionId(sessionId)
                .items(new ArrayList<>())
                .build();
        when(cartRepository.findBySessionIdWithItems(sessionId)).thenReturn(Optional.of(guestCart));

        CartResponse result = cartService.getGuestCart(sessionId);

        assertThat(result.getId()).isEqualTo(2L);
    }

    @Test
    @DisplayName("Should add item to cart")
    void addToCart_ShouldAddNewItem() {
        CartItemRequest request = CartItemRequest.builder()
                .productId(1L)
                .quantity(2)
                .build();

        when(cartRepository.findByUserIdWithItems(1L)).thenReturn(Optional.of(testCart));
        when(productRepository.findById(1L)).thenReturn(Optional.of(testProduct));
        when(cartItemRepository.findByCartIdAndProductIdAndVariantIsNull(1L, 1L))
                .thenReturn(Optional.empty());
        when(cartItemRepository.save(any(CartItem.class))).thenReturn(testCartItem);

        CartResponse result = cartService.addToCart(1L, request);

        assertThat(result).isNotNull();
        verify(cartItemRepository).save(any(CartItem.class));
    }

    @Test
    @DisplayName("Should update quantity when item already in cart")
    void addToCart_ShouldUpdateQuantity_WhenItemExists() {
        CartItemRequest request = CartItemRequest.builder()
                .productId(1L)
                .quantity(3)
                .build();

        testCart.getItems().add(testCartItem);

        when(cartRepository.findByUserIdWithItems(1L)).thenReturn(Optional.of(testCart));
        when(productRepository.findById(1L)).thenReturn(Optional.of(testProduct));
        when(cartItemRepository.findByCartIdAndProductIdAndVariantIsNull(1L, 1L))
                .thenReturn(Optional.of(testCartItem));
        when(cartItemRepository.save(any(CartItem.class))).thenAnswer(i -> i.getArgument(0));

        cartService.addToCart(1L, request);

        verify(cartItemRepository).save(argThat(item -> item.getQuantity() == 5));
    }

    @Test
    @DisplayName("Should throw exception when product not found")
    void addToCart_ShouldThrowException_WhenProductNotFound() {
        CartItemRequest request = CartItemRequest.builder()
                .productId(999L)
                .quantity(1)
                .build();

        when(cartRepository.findByUserIdWithItems(1L)).thenReturn(Optional.of(testCart));
        when(productRepository.findById(999L)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> cartService.addToCart(1L, request))
                .isInstanceOf(ResourceNotFoundException.class)
                .hasMessageContaining("Product not found");
    }

    @Test
    @DisplayName("Should throw exception when not enough stock")
    void addToCart_ShouldThrowException_WhenNotEnoughStock() {
        testProduct.setStock(1);
        CartItemRequest request = CartItemRequest.builder()
                .productId(1L)
                .quantity(10)
                .build();

        when(cartRepository.findByUserIdWithItems(1L)).thenReturn(Optional.of(testCart));
        when(productRepository.findById(1L)).thenReturn(Optional.of(testProduct));
        when(cartItemRepository.findByCartIdAndProductIdAndVariantIsNull(1L, 1L))
                .thenReturn(Optional.empty());

        assertThatThrownBy(() -> cartService.addToCart(1L, request))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("Not enough stock");
    }

    @Test
    @DisplayName("Should update cart item quantity")
    void updateCartItem_ShouldUpdateQuantity() {
        testCart.getItems().add(testCartItem);
        when(cartRepository.findByUserIdWithItems(1L)).thenReturn(Optional.of(testCart));
        when(cartItemRepository.findById(1L)).thenReturn(Optional.of(testCartItem));
        when(cartItemRepository.save(any(CartItem.class))).thenAnswer(i -> i.getArgument(0));

        CartResponse result = cartService.updateCartItem(1L, 1L, 5);

        verify(cartItemRepository).save(argThat(item -> item.getQuantity() == 5));
    }

    @Test
    @DisplayName("Should remove item when quantity is zero or less")
    void updateCartItem_ShouldRemoveItem_WhenQuantityZero() {
        testCart.getItems().add(testCartItem);
        when(cartRepository.findByUserIdWithItems(1L)).thenReturn(Optional.of(testCart));
        when(cartItemRepository.findById(1L)).thenReturn(Optional.of(testCartItem));

        cartService.updateCartItem(1L, 1L, 0);

        verify(cartItemRepository).delete(testCartItem);
    }

    @Test
    @DisplayName("Should remove item from cart")
    void removeFromCart_ShouldDeleteItem() {
        testCart.getItems().add(testCartItem);
        when(cartRepository.findByUserIdWithItems(1L)).thenReturn(Optional.of(testCart));
        when(cartItemRepository.findById(1L)).thenReturn(Optional.of(testCartItem));

        cartService.removeFromCart(1L, 1L);

        verify(cartItemRepository).delete(testCartItem);
    }

    @Test
    @DisplayName("Should clear all items from cart")
    void clearCart_ShouldDeleteAllItems() {
        when(cartRepository.findByUserId(1L)).thenReturn(Optional.of(testCart));

        cartService.clearCart(1L);

        verify(cartItemRepository).deleteAllByCartId(1L);
    }

    @Test
    @DisplayName("Should merge guest cart with user cart")
    void mergeGuestCart_ShouldCombineCarts() {
        String sessionId = "session123";
        Cart guestCart = Cart.builder()
                .id(2L)
                .sessionId(sessionId)
                .items(new ArrayList<>())
                .build();
        CartItem guestItem = CartItem.builder()
                .id(2L)
                .cart(guestCart)
                .product(testProduct)
                .quantity(1)
                .build();
        guestCart.getItems().add(guestItem);

        when(cartRepository.findBySessionIdWithItems(sessionId)).thenReturn(Optional.of(guestCart));
        when(cartRepository.findByUserIdWithItems(1L)).thenReturn(Optional.of(testCart));
        when(productRepository.findById(1L)).thenReturn(Optional.of(testProduct));
        when(cartItemRepository.findByCartIdAndProductIdAndVariantIsNull(any(), any()))
                .thenReturn(Optional.empty());
        when(cartItemRepository.save(any(CartItem.class))).thenReturn(testCartItem);

        CartResponse result = cartService.mergeGuestCart(1L, sessionId);

        assertThat(result).isNotNull();
        verify(cartRepository).delete(guestCart);
    }
}
