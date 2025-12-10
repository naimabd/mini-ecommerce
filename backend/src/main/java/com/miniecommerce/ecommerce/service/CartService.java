package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.CartItemRequest;
import com.miniecommerce.ecommerce.dto.CartResponse;
import com.miniecommerce.ecommerce.exception.BadRequestException;
import com.miniecommerce.ecommerce.exception.ResourceNotFoundException;
import com.miniecommerce.ecommerce.model.*;
import com.miniecommerce.ecommerce.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;

@Service
@RequiredArgsConstructor
public class CartService {

    private final CartRepository cartRepository;
    private final CartItemRepository cartItemRepository;
    private final ProductRepository productRepository;
    private final ProductVariantRepository productVariantRepository;
    private final UserRepository userRepository;

    public CartResponse getCart(Long userId) {
        Cart cart = getOrCreateCart(userId, null);
        return CartResponse.fromEntity(cart);
    }

    public CartResponse getGuestCart(String sessionId) {
        Cart cart = getOrCreateCart(null, sessionId);
        return CartResponse.fromEntity(cart);
    }

    @Transactional
    public CartResponse addToCart(Long userId, CartItemRequest request) {
        return addToCartInternal(userId, null, request);
    }

    @Transactional
    public CartResponse addToGuestCart(String sessionId, CartItemRequest request) {
        return addToCartInternal(null, sessionId, request);
    }

    private CartResponse addToCartInternal(Long userId, String sessionId, CartItemRequest request) {
        Cart cart = getOrCreateCart(userId, sessionId);

        Product product = productRepository.findById(request.getProductId())
                .orElseThrow(() -> new ResourceNotFoundException("Product not found"));

        ProductVariant variant = null;
        Integer availableStock = product.getStock();

        if (request.getVariantId() != null) {
            variant = productVariantRepository.findById(request.getVariantId())
                    .orElseThrow(() -> new ResourceNotFoundException("Variant not found"));
            if (!variant.getProduct().getId().equals(product.getId())) {
                throw new BadRequestException("Variant does not belong to this product");
            }
            availableStock = variant.getStock();
        }

        // Check if item already exists in cart
        Optional<CartItem> existingItem = request.getVariantId() != null
                ? cartItemRepository.findByCartIdAndProductIdAndVariantId(cart.getId(), product.getId(), request.getVariantId())
                : cartItemRepository.findByCartIdAndProductIdAndVariantIsNull(cart.getId(), product.getId());

        if (existingItem.isPresent()) {
            CartItem item = existingItem.get();
            int newQuantity = item.getQuantity() + request.getQuantity();
            if (newQuantity > availableStock) {
                throw new BadRequestException("Not enough stock available. Available: " + availableStock);
            }
            item.setQuantity(newQuantity);
            cartItemRepository.save(item);
        } else {
            if (request.getQuantity() > availableStock) {
                throw new BadRequestException("Not enough stock available. Available: " + availableStock);
            }
            CartItem newItem = CartItem.builder()
                    .cart(cart)
                    .product(product)
                    .variant(variant)
                    .quantity(request.getQuantity())
                    .build();
            cart.addItem(newItem);
            cartItemRepository.save(newItem);
        }

        return CartResponse.fromEntity(cart);
    }

    @Transactional
    public CartResponse updateCartItem(Long userId, Long itemId, Integer quantity) {
        Cart cart = getOrCreateCart(userId, null);
        return updateCartItemInternal(cart, itemId, quantity);
    }

    @Transactional
    public CartResponse updateGuestCartItem(String sessionId, Long itemId, Integer quantity) {
        Cart cart = getOrCreateCart(null, sessionId);
        return updateCartItemInternal(cart, itemId, quantity);
    }

    private CartResponse updateCartItemInternal(Cart cart, Long itemId, Integer quantity) {
        CartItem item = cartItemRepository.findById(itemId)
                .orElseThrow(() -> new ResourceNotFoundException("Cart item not found"));

        if (!item.getCart().getId().equals(cart.getId())) {
            throw new BadRequestException("Item does not belong to this cart");
        }

        Integer availableStock = item.getVariant() != null
                ? item.getVariant().getStock()
                : item.getProduct().getStock();

        if (quantity > availableStock) {
            throw new BadRequestException("Not enough stock available. Available: " + availableStock);
        }

        if (quantity <= 0) {
            cart.removeItem(item);
            cartItemRepository.delete(item);
        } else {
            item.setQuantity(quantity);
            cartItemRepository.save(item);
        }

        return CartResponse.fromEntity(cart);
    }

    @Transactional
    public CartResponse removeFromCart(Long userId, Long itemId) {
        Cart cart = getOrCreateCart(userId, null);
        return removeFromCartInternal(cart, itemId);
    }

    @Transactional
    public CartResponse removeFromGuestCart(String sessionId, Long itemId) {
        Cart cart = getOrCreateCart(null, sessionId);
        return removeFromCartInternal(cart, itemId);
    }

    private CartResponse removeFromCartInternal(Cart cart, Long itemId) {
        CartItem item = cartItemRepository.findById(itemId)
                .orElseThrow(() -> new ResourceNotFoundException("Cart item not found"));

        if (!item.getCart().getId().equals(cart.getId())) {
            throw new BadRequestException("Item does not belong to this cart");
        }

        cart.removeItem(item);
        cartItemRepository.delete(item);

        return CartResponse.fromEntity(cart);
    }

    @Transactional
    public void clearCart(Long userId) {
        Cart cart = cartRepository.findByUserId(userId).orElse(null);
        if (cart != null) {
            cartItemRepository.deleteAllByCartId(cart.getId());
            cart.getItems().clear();
        }
    }

    @Transactional
    public void clearGuestCart(String sessionId) {
        Cart cart = cartRepository.findBySessionId(sessionId).orElse(null);
        if (cart != null) {
            cartItemRepository.deleteAllByCartId(cart.getId());
            cart.getItems().clear();
        }
    }

    @Transactional
    public CartResponse mergeGuestCart(Long userId, String sessionId) {
        Cart guestCart = cartRepository.findBySessionIdWithItems(sessionId).orElse(null);
        Cart userCart = getOrCreateCart(userId, null);

        if (guestCart != null && !guestCart.getItems().isEmpty()) {
            for (CartItem guestItem : guestCart.getItems()) {
                CartItemRequest request = CartItemRequest.builder()
                        .productId(guestItem.getProduct().getId())
                        .variantId(guestItem.getVariant() != null ? guestItem.getVariant().getId() : null)
                        .quantity(guestItem.getQuantity())
                        .build();
                try {
                    addToCartInternal(userId, null, request);
                } catch (BadRequestException e) {
                    // Skip items that can't be added (e.g., out of stock)
                }
            }
            cartRepository.delete(guestCart);
        }

        return CartResponse.fromEntity(userCart);
    }

    private Cart getOrCreateCart(Long userId, String sessionId) {
        if (userId != null) {
            return cartRepository.findByUserIdWithItems(userId)
                    .orElseGet(() -> {
                        User user = userRepository.findById(userId)
                                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
                        Cart newCart = Cart.builder().user(user).build();
                        return cartRepository.save(newCart);
                    });
        } else if (sessionId != null) {
            return cartRepository.findBySessionIdWithItems(sessionId)
                    .orElseGet(() -> {
                        Cart newCart = Cart.builder().sessionId(sessionId).build();
                        return cartRepository.save(newCart);
                    });
        }
        throw new BadRequestException("Either userId or sessionId is required");
    }
}
