package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.ReviewRequest;
import com.miniecommerce.ecommerce.dto.ReviewResponse;
import com.miniecommerce.ecommerce.exception.BadRequestException;
import com.miniecommerce.ecommerce.exception.ResourceNotFoundException;
import com.miniecommerce.ecommerce.model.Product;
import com.miniecommerce.ecommerce.model.Review;
import com.miniecommerce.ecommerce.model.User;
import com.miniecommerce.ecommerce.repository.OrderRepository;
import com.miniecommerce.ecommerce.repository.ProductRepository;
import com.miniecommerce.ecommerce.repository.ReviewRepository;
import com.miniecommerce.ecommerce.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class ReviewService {

    private final ReviewRepository reviewRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;
    private final OrderRepository orderRepository;

    public Page<ReviewResponse> getProductReviews(Long productId, Pageable pageable) {
        return reviewRepository.findByProductIdAndIsApprovedTrueOrderByCreatedAtDesc(productId, pageable)
                .map(ReviewResponse::fromEntity);
    }

    public Page<ReviewResponse> getUserReviews(Long userId, Pageable pageable) {
        return reviewRepository.findByUserIdOrderByCreatedAtDesc(userId, pageable)
                .map(ReviewResponse::fromEntity);
    }

    public Map<String, Object> getProductRatingStats(Long productId) {
        Map<String, Object> stats = new HashMap<>();
        stats.put("averageRating", reviewRepository.getAverageRatingByProductId(productId));
        stats.put("totalReviews", reviewRepository.countApprovedByProductId(productId));

        List<Object[]> distribution = reviewRepository.getRatingDistributionByProductId(productId);
        Map<Integer, Long> ratingCounts = new HashMap<>();
        for (int i = 1; i <= 5; i++) {
            ratingCounts.put(i, 0L);
        }
        for (Object[] row : distribution) {
            ratingCounts.put((Integer) row[0], (Long) row[1]);
        }
        stats.put("ratingDistribution", ratingCounts);

        return stats;
    }

    @Transactional
    public ReviewResponse createReview(Long userId, ReviewRequest request) {
        // Check if user already reviewed this product
        if (reviewRepository.existsByProductIdAndUserId(request.getProductId(), userId)) {
            throw new BadRequestException("You have already reviewed this product");
        }

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        Product product = productRepository.findById(request.getProductId())
                .orElseThrow(() -> new ResourceNotFoundException("Product not found"));

        // Check if user has purchased this product (verified purchase)
        boolean isVerifiedPurchase = orderRepository.existsByUserIdAndProductId(userId, request.getProductId());

        Review review = Review.builder()
                .product(product)
                .user(user)
                .rating(request.getRating())
                .title(request.getTitle())
                .comment(request.getComment())
                .isVerifiedPurchase(isVerifiedPurchase)
                .isApproved(true) // Auto-approve for now
                .build();

        Review saved = reviewRepository.save(review);

        // Update product rating stats
        updateProductRatingStats(product);

        return ReviewResponse.fromEntity(saved);
    }

    @Transactional
    public ReviewResponse updateReview(Long userId, Long reviewId, ReviewRequest request) {
        Review review = reviewRepository.findById(reviewId)
                .orElseThrow(() -> new ResourceNotFoundException("Review not found"));

        if (!review.getUser().getId().equals(userId)) {
            throw new BadRequestException("You can only update your own reviews");
        }

        review.setRating(request.getRating());
        review.setTitle(request.getTitle());
        review.setComment(request.getComment());

        Review saved = reviewRepository.save(review);

        // Update product rating stats
        updateProductRatingStats(review.getProduct());

        return ReviewResponse.fromEntity(saved);
    }

    @Transactional
    public void deleteReview(Long userId, Long reviewId) {
        Review review = reviewRepository.findById(reviewId)
                .orElseThrow(() -> new ResourceNotFoundException("Review not found"));

        if (!review.getUser().getId().equals(userId)) {
            throw new BadRequestException("You can only delete your own reviews");
        }

        Product product = review.getProduct();
        reviewRepository.delete(review);

        // Update product rating stats
        updateProductRatingStats(product);
    }

    @Transactional
    public void markHelpful(Long reviewId) {
        reviewRepository.incrementHelpfulCount(reviewId);
    }

    private void updateProductRatingStats(Product product) {
        Double avgRating = reviewRepository.getAverageRatingByProductId(product.getId());
        long count = reviewRepository.countApprovedByProductId(product.getId());

        product.setAverageRating(avgRating != null ? Math.round(avgRating * 10.0) / 10.0 : 0.0);
        product.setReviewCount((int) count);
        productRepository.save(product);
    }

    // Admin methods
    public Page<ReviewResponse> getPendingReviews(Pageable pageable) {
        return reviewRepository.findByIsApprovedFalseOrderByCreatedAtAsc(pageable)
                .map(ReviewResponse::fromEntity);
    }

    @Transactional
    public void approveReview(Long reviewId) {
        Review review = reviewRepository.findById(reviewId)
                .orElseThrow(() -> new ResourceNotFoundException("Review not found"));
        review.setIsApproved(true);
        reviewRepository.save(review);
        updateProductRatingStats(review.getProduct());
    }

    @Transactional
    public void rejectReview(Long reviewId) {
        Review review = reviewRepository.findById(reviewId)
                .orElseThrow(() -> new ResourceNotFoundException("Review not found"));
        reviewRepository.delete(review);
    }
}
