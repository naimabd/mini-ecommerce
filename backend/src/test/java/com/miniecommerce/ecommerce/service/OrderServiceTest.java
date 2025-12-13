package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.CreateOrderRequest;
import com.miniecommerce.ecommerce.dto.OrderItemRequest;
import com.miniecommerce.ecommerce.dto.OrderResponse;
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
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class OrderServiceTest {

    @Mock
    private OrderRepository orderRepository;

    @Mock
    private ProductRepository productRepository;

    @Mock
    private UserRepository userRepository;

    @InjectMocks
    private OrderService orderService;

    private User testUser;
    private Product testProduct;
    private Order testOrder;

    @BeforeEach
    void setUp() {
        testUser = User.builder()
                .id(1L)
                .email("test@example.com")
                .role(Role.USER)
                .build();

        testProduct = Product.builder()
                .id(1L)
                .name("Test Product")
                .price(29.99)
                .stock(50)
                .isActive(true)
                .build();

        testOrder = Order.builder()
                .id(1L)
                .orderNumber("ORD-001")
                .user(testUser)
                .status(OrderStatus.CONFIRMED)
                .total(59.98)
                .subtotal(59.98)
                .items(new ArrayList<>())
                .createdAt(LocalDateTime.now())
                .build();

        OrderItem item = OrderItem.builder()
                .id(1L)
                .order(testOrder)
                .product(testProduct)
                .quantity(2)
                .priceAtPurchase(29.99)
                .build();
        testOrder.getItems().add(item);
    }

    @Test
    @DisplayName("Should create order with valid items")
    void createOrder_ShouldCreateOrder_WhenValidRequest() {
        OrderItemRequest itemRequest = OrderItemRequest.builder()
                .productId(1L)
                .quantity(2)
                .build();

        CreateOrderRequest request = CreateOrderRequest.builder()
                .items(List.of(itemRequest))
                .build();

        when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
        when(productRepository.findById(1L)).thenReturn(Optional.of(testProduct));
        when(productRepository.decrementStock(anyLong(), anyInt())).thenReturn(1);
        when(orderRepository.save(any(Order.class))).thenReturn(testOrder);

        OrderResponse result = orderService.createOrder(1L, request);

        assertThat(result).isNotNull();
        verify(productRepository).decrementStock(1L, 2);
    }

    @Test
    @DisplayName("Should throw exception when product not found")
    void createOrder_ShouldThrowException_WhenProductNotFound() {
        OrderItemRequest itemRequest = OrderItemRequest.builder()
                .productId(999L)
                .quantity(1)
                .build();

        CreateOrderRequest request = CreateOrderRequest.builder()
                .items(List.of(itemRequest))
                .build();

        when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
        when(productRepository.findById(999L)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> orderService.createOrder(1L, request))
                .isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    @DisplayName("Should throw exception when order has no items")
    void createOrder_ShouldThrowException_WhenNoItems() {
        CreateOrderRequest request = CreateOrderRequest.builder()
                .items(new ArrayList<>())
                .build();

        when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));

        assertThatThrownBy(() -> orderService.createOrder(1L, request))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("at least one item");
    }

    @Test
    @DisplayName("Should get user orders")
    void getUserOrders_ShouldReturnUserOrders() {
        Pageable pageable = PageRequest.of(0, 10);
        Page<Order> orderPage = new PageImpl<>(List.of(testOrder));
        when(orderRepository.findByUserIdOrderByCreatedAtDesc(1L, pageable))
                .thenReturn(orderPage);

        Page<OrderResponse> result = orderService.getUserOrders(1L, pageable);

        assertThat(result.getContent()).hasSize(1);
    }

    @Test
    @DisplayName("Should get all orders with pagination")
    void getAllOrders_ShouldReturnPaginatedOrders() {
        Pageable pageable = PageRequest.of(0, 10);
        Page<Order> orderPage = new PageImpl<>(List.of(testOrder));
        when(orderRepository.findAllOrderByCreatedAtDesc(pageable))
                .thenReturn(orderPage);

        Page<OrderResponse> result = orderService.getAllOrders(pageable);

        assertThat(result.getContent()).hasSize(1);
    }
}
