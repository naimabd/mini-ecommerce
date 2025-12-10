package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.BannerLinkType;
import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class BannerRequest {

    @NotBlank(message = "Title is required")
    private String title;

    private String subtitle;

    private String imageUrl;

    private String backgroundColor;

    private String textColor;

    private BannerLinkType linkType;

    private String linkValue;

    private Integer sortOrder;

    private Boolean isActive;

    private LocalDateTime startDate;

    private LocalDateTime endDate;
}
