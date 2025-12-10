package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.AttributeType;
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
public class AttributeTypeResponse {
    private Long id;
    private String name;
    private String displayName;
    private Integer sortOrder;
    private Boolean isActive;
    private List<AttributeValueResponse> values;

    public static AttributeTypeResponse fromEntity(AttributeType attributeType) {
        return fromEntity(attributeType, false);
    }

    public static AttributeTypeResponse fromEntity(AttributeType attributeType, boolean includeValues) {
        AttributeTypeResponseBuilder builder = AttributeTypeResponse.builder()
                .id(attributeType.getId())
                .name(attributeType.getName())
                .displayName(attributeType.getDisplayName())
                .sortOrder(attributeType.getSortOrder())
                .isActive(attributeType.getIsActive());

        if (includeValues && attributeType.getValues() != null && !attributeType.getValues().isEmpty()) {
            builder.values(attributeType.getValues().stream()
                    .filter(v -> v.getIsActive())
                    .map(AttributeValueResponse::fromEntity)
                    .collect(Collectors.toList()));
        }

        return builder.build();
    }
}
