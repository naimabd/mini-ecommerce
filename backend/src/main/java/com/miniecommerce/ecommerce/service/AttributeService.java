package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.*;
import com.miniecommerce.ecommerce.exception.BadRequestException;
import com.miniecommerce.ecommerce.exception.ResourceNotFoundException;
import com.miniecommerce.ecommerce.model.AttributeType;
import com.miniecommerce.ecommerce.model.AttributeValue;
import com.miniecommerce.ecommerce.repository.AttributeTypeRepository;
import com.miniecommerce.ecommerce.repository.AttributeValueRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class AttributeService {

    private final AttributeTypeRepository attributeTypeRepository;
    private final AttributeValueRepository attributeValueRepository;

    // ============== Attribute Types ==============

    public List<AttributeTypeResponse> getAllAttributeTypes() {
        return attributeTypeRepository.findByIsActiveTrueOrderBySortOrderAsc()
                .stream()
                .map(at -> AttributeTypeResponse.fromEntity(at, true))
                .collect(Collectors.toList());
    }

    public AttributeTypeResponse getAttributeType(Long id) {
        AttributeType attributeType = attributeTypeRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Attribute type not found"));
        return AttributeTypeResponse.fromEntity(attributeType, true);
    }

    public AttributeTypeResponse getAttributeTypeByName(String name) {
        AttributeType attributeType = attributeTypeRepository.findByNameIgnoreCase(name)
                .orElseThrow(() -> new ResourceNotFoundException("Attribute type not found: " + name));
        return AttributeTypeResponse.fromEntity(attributeType, true);
    }

    @Transactional
    public AttributeTypeResponse createAttributeType(AttributeTypeRequest request) {
        if (attributeTypeRepository.existsByNameIgnoreCase(request.getName())) {
            throw new BadRequestException("Attribute type with name '" + request.getName() + "' already exists");
        }

        AttributeType attributeType = AttributeType.builder()
                .name(request.getName().toLowerCase())
                .displayName(request.getDisplayName())
                .sortOrder(request.getSortOrder())
                .isActive(request.getIsActive())
                .build();

        AttributeType saved = attributeTypeRepository.save(attributeType);
        return AttributeTypeResponse.fromEntity(saved, false);
    }

    @Transactional
    public AttributeTypeResponse updateAttributeType(Long id, AttributeTypeRequest request) {
        AttributeType attributeType = attributeTypeRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Attribute type not found"));

        // Check for duplicate name if changed
        if (!attributeType.getName().equalsIgnoreCase(request.getName())) {
            if (attributeTypeRepository.existsByNameIgnoreCase(request.getName())) {
                throw new BadRequestException("Attribute type with name '" + request.getName() + "' already exists");
            }
        }

        attributeType.setName(request.getName().toLowerCase());
        attributeType.setDisplayName(request.getDisplayName());
        attributeType.setSortOrder(request.getSortOrder());
        attributeType.setIsActive(request.getIsActive());

        AttributeType saved = attributeTypeRepository.save(attributeType);
        return AttributeTypeResponse.fromEntity(saved, true);
    }

    @Transactional
    public void deleteAttributeType(Long id) {
        AttributeType attributeType = attributeTypeRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Attribute type not found"));

        // Soft delete
        attributeType.setIsActive(false);
        attributeTypeRepository.save(attributeType);
    }

    // ============== Attribute Values ==============

    public List<AttributeValueResponse> getValuesByAttributeType(Long attributeTypeId) {
        return attributeValueRepository.findByAttributeTypeIdAndIsActiveTrueOrderBySortOrderAsc(attributeTypeId)
                .stream()
                .map(AttributeValueResponse::fromEntity)
                .collect(Collectors.toList());
    }

    public AttributeValueResponse getAttributeValue(Long id) {
        AttributeValue attributeValue = attributeValueRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Attribute value not found"));
        return AttributeValueResponse.fromEntity(attributeValue);
    }

    @Transactional
    public AttributeValueResponse createAttributeValue(AttributeValueRequest request) {
        AttributeType attributeType = attributeTypeRepository.findById(request.getAttributeTypeId())
                .orElseThrow(() -> new ResourceNotFoundException("Attribute type not found"));

        if (attributeValueRepository.existsByAttributeTypeIdAndValueIgnoreCase(
                request.getAttributeTypeId(), request.getValue())) {
            throw new BadRequestException("Value '" + request.getValue() +
                    "' already exists for attribute type '" + attributeType.getDisplayName() + "'");
        }

        AttributeValue attributeValue = AttributeValue.builder()
                .attributeType(attributeType)
                .value(request.getValue().toLowerCase())
                .displayValue(request.getDisplayValue())
                .colorCode(request.getColorCode())
                .sortOrder(request.getSortOrder())
                .isActive(request.getIsActive())
                .build();

        AttributeValue saved = attributeValueRepository.save(attributeValue);
        return AttributeValueResponse.fromEntity(saved);
    }

    @Transactional
    public AttributeValueResponse updateAttributeValue(Long id, AttributeValueRequest request) {
        AttributeValue attributeValue = attributeValueRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Attribute value not found"));

        // Check for duplicate value if changed
        if (!attributeValue.getValue().equalsIgnoreCase(request.getValue())) {
            if (attributeValueRepository.existsByAttributeTypeIdAndValueIgnoreCase(
                    attributeValue.getAttributeType().getId(), request.getValue())) {
                throw new BadRequestException("Value '" + request.getValue() +
                        "' already exists for this attribute type");
            }
        }

        attributeValue.setValue(request.getValue().toLowerCase());
        attributeValue.setDisplayValue(request.getDisplayValue());
        attributeValue.setColorCode(request.getColorCode());
        attributeValue.setSortOrder(request.getSortOrder());
        attributeValue.setIsActive(request.getIsActive());

        AttributeValue saved = attributeValueRepository.save(attributeValue);
        return AttributeValueResponse.fromEntity(saved);
    }

    @Transactional
    public void deleteAttributeValue(Long id) {
        AttributeValue attributeValue = attributeValueRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Attribute value not found"));

        // Soft delete
        attributeValue.setIsActive(false);
        attributeValueRepository.save(attributeValue);
    }

    // ============== Bulk Operations ==============

    @Transactional
    public List<AttributeValueResponse> createAttributeValues(Long attributeTypeId, List<AttributeValueRequest> requests) {
        AttributeType attributeType = attributeTypeRepository.findById(attributeTypeId)
                .orElseThrow(() -> new ResourceNotFoundException("Attribute type not found"));

        return requests.stream()
                .map(request -> {
                    request.setAttributeTypeId(attributeTypeId);
                    return createAttributeValue(request);
                })
                .collect(Collectors.toList());
    }

    public List<AttributeValueResponse> getAttributeValuesByIds(List<Long> ids) {
        return attributeValueRepository.findAllByIdsAndActive(ids)
                .stream()
                .map(AttributeValueResponse::fromEntity)
                .collect(Collectors.toList());
    }
}
