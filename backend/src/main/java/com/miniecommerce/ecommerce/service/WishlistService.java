package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.WishlistItemResponse;
import com.miniecommerce.ecommerce.exception.BadRequestException;
import com.miniecommerce.ecommerce.exception.ResourceNotFoundException;
import com.miniecommerce.ecommerce.model.Product;
import com.miniecommerce.ecommerce.model.User;
import com.miniecommerce.ecommerce.model.WishlistItem;
import com.miniecommerce.ecommerce.repository.ProductRepository;
import com.miniecommerce.ecommerce.repository.UserRepository;
import com.miniecommerce.ecommerce.repository.WishlistItemRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class WishlistService {

    private final WishlistItemRepository wishlistItemRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;

    public Page<WishlistItemResponse> getUserWishlist(Long userId, Pageable pageable) {
        return wishlistItemRepository.findByUserIdOrderByAddedAtDesc(userId, pageable)
                .map(WishlistItemResponse::fromEntity);
    }

    public List<Long> getUserWishlistProductIds(Long userId) {
        return wishlistItemRepository.findProductIdsByUserId(userId);
    }

    public boolean isInWishlist(Long userId, Long productId) {
        return wishlistItemRepository.existsByUserIdAndProductId(userId, productId);
    }

    @Transactional
    public WishlistItemResponse addToWishlist(Long userId, Long productId) {
        if (wishlistItemRepository.existsByUserIdAndProductId(userId, productId)) {
            throw new BadRequestException("Product is already in wishlist");
        }

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found"));

        WishlistItem item = WishlistItem.builder()
                .user(user)
                .product(product)
                .build();

        WishlistItem saved = wishlistItemRepository.save(item);
        return WishlistItemResponse.fromEntity(saved);
    }

    @Transactional
    public void removeFromWishlist(Long userId, Long productId) {
        if (!wishlistItemRepository.existsByUserIdAndProductId(userId, productId)) {
            throw new ResourceNotFoundException("Product not found in wishlist");
        }
        wishlistItemRepository.deleteByUserIdAndProductId(userId, productId);
    }

    @Transactional
    public void clearWishlist(Long userId) {
        List<WishlistItem> items = wishlistItemRepository.findByUserIdOrderByAddedAtDesc(userId);
        wishlistItemRepository.deleteAll(items);
    }

    public long getWishlistCount(Long userId) {
        return wishlistItemRepository.countByUserId(userId);
    }
}
