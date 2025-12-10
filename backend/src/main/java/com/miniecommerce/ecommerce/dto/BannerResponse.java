package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.Banner;
import com.miniecommerce.ecommerce.model.BannerLinkType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class BannerResponse {

    private Long id;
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
    private LocalDateTime createdAt;

    public static BannerResponse fromEntity(Banner banner) {
        return BannerResponse.builder()
                .id(banner.getId())
                .title(banner.getTitle())
                .subtitle(banner.getSubtitle())
                .imageUrl(banner.getImageUrl())
                .backgroundColor(banner.getBackgroundColor())
                .textColor(banner.getTextColor())
                .linkType(banner.getLinkType())
                .linkValue(banner.getLinkValue())
                .sortOrder(banner.getSortOrder())
                .isActive(banner.getIsActive())
                .startDate(banner.getStartDate())
                .endDate(banner.getEndDate())
                .createdAt(banner.getCreatedAt())
                .build();
    }
}
