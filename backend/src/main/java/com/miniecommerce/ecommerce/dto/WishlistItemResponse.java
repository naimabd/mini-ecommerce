package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.WishlistItem;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class WishlistItemResponse {
    private Long id;
    private Long productId;
    private String productName;
    private String productImage;
    private Double productPrice;
    private Integer productStock;
    private Boolean inStock;
    private LocalDateTime addedAt;

    public static WishlistItemResponse fromEntity(WishlistItem item) {
        return WishlistItemResponse.builder()
                .id(item.getId())
                .productId(item.getProduct().getId())
                .productName(item.getProduct().getName())
                .productImage(item.getProduct().getImageUrl())
                .productPrice(item.getProduct().getPrice())
                .productStock(item.getProduct().getStock())
                .inStock(item.getProduct().getStock() > 0)
                .addedAt(item.getAddedAt())
                .build();
    }
}
