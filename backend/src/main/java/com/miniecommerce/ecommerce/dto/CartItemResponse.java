package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.CartItem;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CartItemResponse {
    private Long id;
    private Long productId;
    private String productName;
    private String productImage;
    private Long variantId;
    private String variantName;
    private Integer quantity;
    private Double unitPrice;
    private Double itemTotal;
    private Integer availableStock;
    private Boolean inStock;

    public static CartItemResponse fromEntity(CartItem item) {
        Integer stock = item.getVariant() != null
                ? item.getVariant().getStock()
                : item.getProduct().getStock();

        return CartItemResponse.builder()
                .id(item.getId())
                .productId(item.getProduct().getId())
                .productName(item.getProduct().getName())
                .productImage(item.getProduct().getImageUrl())
                .variantId(item.getVariant() != null ? item.getVariant().getId() : null)
                .variantName(item.getVariant() != null ? item.getVariant().getName() : null)
                .quantity(item.getQuantity())
                .unitPrice(item.getUnitPrice())
                .itemTotal(item.getItemTotal())
                .availableStock(stock)
                .inStock(stock > 0)
                .build();
    }
}
