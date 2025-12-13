package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.CouponRequest;
import com.miniecommerce.ecommerce.dto.CouponResponse;
import com.miniecommerce.ecommerce.exception.BadRequestException;
import com.miniecommerce.ecommerce.exception.ResourceNotFoundException;
import com.miniecommerce.ecommerce.model.Coupon;
import com.miniecommerce.ecommerce.model.CouponType;
import com.miniecommerce.ecommerce.repository.CouponRepository;
import com.miniecommerce.ecommerce.repository.CouponUsageRepository;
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
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class CouponServiceTest {

    @Mock
    private CouponRepository couponRepository;

    @Mock
    private CouponUsageRepository couponUsageRepository;

    @InjectMocks
    private CouponService couponService;

    private Coupon percentageCoupon;
    private Coupon fixedAmountCoupon;
    private Coupon freeShippingCoupon;

    @BeforeEach
    void setUp() {
        percentageCoupon = Coupon.builder()
                .id(1L)
                .code("SAVE10")
                .description("10% off")
                .type(CouponType.PERCENTAGE)
                .value(10.0)
                .isActive(true)
                .build();

        fixedAmountCoupon = Coupon.builder()
                .id(2L)
                .code("SAVE20")
                .description("$20 off")
                .type(CouponType.FIXED_AMOUNT)
                .value(20.0)
                .minOrderAmount(50.0)
                .isActive(true)
                .build();

        freeShippingCoupon = Coupon.builder()
                .id(3L)
                .code("FREESHIP")
                .description("Free shipping")
                .type(CouponType.FREE_SHIPPING)
                .value(0.0)
                .isActive(true)
                .build();
    }

    @Test
    @DisplayName("Should validate valid percentage coupon")
    void validateCoupon_ShouldReturnCoupon_WhenValid() {
        when(couponRepository.findByCodeIgnoreCase("SAVE10"))
                .thenReturn(Optional.of(percentageCoupon));

        CouponResponse result = couponService.validateCoupon("SAVE10", null, 100.0);

        assertThat(result.getCode()).isEqualTo("SAVE10");
        assertThat(result.getType()).isEqualTo(CouponType.PERCENTAGE);
    }

    @Test
    @DisplayName("Should throw exception for invalid coupon code")
    void validateCoupon_ShouldThrowException_WhenInvalidCode() {
        when(couponRepository.findByCodeIgnoreCase("INVALID"))
                .thenReturn(Optional.empty());

        assertThatThrownBy(() -> couponService.validateCoupon("INVALID", null, 100.0))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("Invalid coupon code");
    }

    @Test
    @DisplayName("Should throw exception when coupon is expired")
    void validateCoupon_ShouldThrowException_WhenExpired() {
        percentageCoupon.setValidUntil(LocalDateTime.now().minusDays(1));
        when(couponRepository.findByCodeIgnoreCase("SAVE10"))
                .thenReturn(Optional.of(percentageCoupon));

        assertThatThrownBy(() -> couponService.validateCoupon("SAVE10", null, 100.0))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("no longer valid");
    }

    @Test
    @DisplayName("Should throw exception when order total below minimum")
    void validateCoupon_ShouldThrowException_WhenBelowMinimum() {
        when(couponRepository.findByCodeIgnoreCase("SAVE20"))
                .thenReturn(Optional.of(fixedAmountCoupon));

        assertThatThrownBy(() -> couponService.validateCoupon("SAVE20", null, 30.0))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("Minimum order amount");
    }

    @Test
    @DisplayName("Should throw exception when user exceeded usage limit")
    void validateCoupon_ShouldThrowException_WhenExceededUsageLimit() {
        percentageCoupon.setMaxUsesPerUser(1);
        when(couponRepository.findByCodeIgnoreCase("SAVE10"))
                .thenReturn(Optional.of(percentageCoupon));
        when(couponUsageRepository.countByCouponIdAndUserId(1L, 1L)).thenReturn(1L);

        assertThatThrownBy(() -> couponService.validateCoupon("SAVE10", 1L, 100.0))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("maximum number of times");
    }

    @Test
    @DisplayName("Should calculate percentage discount correctly")
    void calculateDiscount_ShouldReturnCorrectPercentageDiscount() {
        when(couponRepository.findByCodeIgnoreCase("SAVE10"))
                .thenReturn(Optional.of(percentageCoupon));

        Double discount = couponService.calculateDiscount("SAVE10", 100.0);

        assertThat(discount).isEqualTo(10.0);
    }

    @Test
    @DisplayName("Should calculate fixed amount discount correctly")
    void calculateDiscount_ShouldReturnCorrectFixedDiscount() {
        when(couponRepository.findByCodeIgnoreCase("SAVE20"))
                .thenReturn(Optional.of(fixedAmountCoupon));

        Double discount = couponService.calculateDiscount("SAVE20", 100.0);

        assertThat(discount).isEqualTo(20.0);
    }

    @Test
    @DisplayName("Should cap discount at max discount amount")
    void calculateDiscount_ShouldCapAtMaxDiscount() {
        percentageCoupon.setMaxDiscountAmount(5.0);
        when(couponRepository.findByCodeIgnoreCase("SAVE10"))
                .thenReturn(Optional.of(percentageCoupon));

        Double discount = couponService.calculateDiscount("SAVE10", 100.0);

        assertThat(discount).isEqualTo(5.0);
    }

    @Test
    @DisplayName("Should get all coupons with pagination")
    void getAllCoupons_ShouldReturnPaginatedCoupons() {
        Pageable pageable = PageRequest.of(0, 10);
        Page<Coupon> couponPage = new PageImpl<>(List.of(percentageCoupon, fixedAmountCoupon));
        when(couponRepository.findAll(pageable)).thenReturn(couponPage);

        Page<CouponResponse> result = couponService.getAllCoupons(pageable);

        assertThat(result.getContent()).hasSize(2);
    }

    @Test
    @DisplayName("Should create new coupon")
    void createCoupon_ShouldSaveAndReturnCoupon() {
        CouponRequest request = CouponRequest.builder()
                .code("NEWCODE")
                .description("New coupon")
                .type(CouponType.PERCENTAGE)
                .value(15.0)
                .isActive(true)
                .build();

        when(couponRepository.existsByCodeIgnoreCase("NEWCODE")).thenReturn(false);
        when(couponRepository.save(any(Coupon.class))).thenAnswer(i -> {
            Coupon c = i.getArgument(0);
            c.setId(4L);
            return c;
        });

        CouponResponse result = couponService.createCoupon(request);

        assertThat(result.getCode()).isEqualTo("NEWCODE");
        verify(couponRepository).save(any(Coupon.class));
    }

    @Test
    @DisplayName("Should throw exception when coupon code already exists")
    void createCoupon_ShouldThrowException_WhenCodeExists() {
        CouponRequest request = CouponRequest.builder()
                .code("SAVE10")
                .description("Duplicate")
                .type(CouponType.PERCENTAGE)
                .value(10.0)
                .build();

        when(couponRepository.existsByCodeIgnoreCase("SAVE10")).thenReturn(true);

        assertThatThrownBy(() -> couponService.createCoupon(request))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("already exists");
    }

    @Test
    @DisplayName("Should update existing coupon")
    void updateCoupon_ShouldUpdateAndReturnCoupon() {
        CouponRequest request = CouponRequest.builder()
                .code("SAVE10")
                .description("Updated description")
                .type(CouponType.PERCENTAGE)
                .value(20.0)
                .isActive(true)
                .build();

        when(couponRepository.findById(1L)).thenReturn(Optional.of(percentageCoupon));
        when(couponRepository.save(any(Coupon.class))).thenAnswer(i -> i.getArgument(0));

        CouponResponse result = couponService.updateCoupon(1L, request);

        assertThat(result.getValue()).isEqualTo(20.0);
        assertThat(result.getDescription()).isEqualTo("Updated description");
    }

    @Test
    @DisplayName("Should soft delete coupon")
    void deleteCoupon_ShouldSetInactive() {
        when(couponRepository.findById(1L)).thenReturn(Optional.of(percentageCoupon));
        when(couponRepository.save(any(Coupon.class))).thenAnswer(i -> i.getArgument(0));

        couponService.deleteCoupon(1L);

        verify(couponRepository).save(argThat(coupon -> !coupon.getIsActive()));
    }

    @Test
    @DisplayName("Should get valid coupons")
    void getValidCoupons_ShouldReturnOnlyValidCoupons() {
        when(couponRepository.findAllValidCoupons(any(LocalDateTime.class)))
                .thenReturn(List.of(percentageCoupon));

        List<CouponResponse> result = couponService.getValidCoupons();

        assertThat(result).hasSize(1);
    }
}
