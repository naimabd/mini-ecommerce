package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.Category;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;
import java.util.stream.Collectors;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CategoryResponse {
    private Long id;
    private String name;
    private String description;
    private String imageUrl;
    private Long parentId;
    private String parentName;
    private Integer sortOrder;
    private Boolean isActive;
    private List<CategoryResponse> children;

    public static CategoryResponse fromEntity(Category category) {
        return fromEntity(category, false);
    }

    public static CategoryResponse fromEntity(Category category, boolean includeChildren) {
        CategoryResponseBuilder builder = CategoryResponse.builder()
                .id(category.getId())
                .name(category.getName())
                .description(category.getDescription())
                .imageUrl(category.getImageUrl())
                .parentId(category.getParent() != null ? category.getParent().getId() : null)
                .parentName(category.getParent() != null ? category.getParent().getName() : null)
                .sortOrder(category.getSortOrder())
                .isActive(category.getIsActive());

        if (includeChildren && category.getChildren() != null && !category.getChildren().isEmpty()) {
            builder.children(category.getChildren().stream()
                    .filter(Category::getIsActive)
                    .map(c -> fromEntity(c, true))
                    .collect(Collectors.toList()));
        }

        return builder.build();
    }
}
