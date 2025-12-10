package com.miniecommerce.ecommerce.dto;

import com.miniecommerce.ecommerce.model.AttributeValue;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AttributeValueResponse {
    private Long id;
    private Long attributeTypeId;
    private String attributeTypeName;
    private String attributeTypeDisplayName;
    private String value;
    private String displayValue;
    private String colorCode;
    private Integer sortOrder;
    private Boolean isActive;

    public static AttributeValueResponse fromEntity(AttributeValue attributeValue) {
        return AttributeValueResponse.builder()
                .id(attributeValue.getId())
                .attributeTypeId(attributeValue.getAttributeType().getId())
                .attributeTypeName(attributeValue.getAttributeType().getName())
                .attributeTypeDisplayName(attributeValue.getAttributeType().getDisplayName())
                .value(attributeValue.getValue())
                .displayValue(attributeValue.getDisplayValue())
                .colorCode(attributeValue.getColorCode())
                .sortOrder(attributeValue.getSortOrder())
                .isActive(attributeValue.getIsActive())
                .build();
    }
}
