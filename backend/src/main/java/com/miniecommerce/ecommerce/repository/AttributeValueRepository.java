package com.miniecommerce.ecommerce.repository;

import com.miniecommerce.ecommerce.model.AttributeValue;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AttributeValueRepository extends JpaRepository<AttributeValue, Long> {

    List<AttributeValue> findByAttributeTypeIdAndIsActiveTrueOrderBySortOrderAsc(Long attributeTypeId);

    List<AttributeValue> findByAttributeTypeIdOrderBySortOrderAsc(Long attributeTypeId);

    Optional<AttributeValue> findByAttributeTypeIdAndValueIgnoreCase(Long attributeTypeId, String value);

    boolean existsByAttributeTypeIdAndValueIgnoreCase(Long attributeTypeId, String value);

    @Query("SELECT av FROM AttributeValue av WHERE av.id IN :ids AND av.isActive = true")
    List<AttributeValue> findAllByIdsAndActive(List<Long> ids);

    @Query("SELECT av FROM AttributeValue av WHERE av.attributeType.name = :typeName AND av.isActive = true ORDER BY av.sortOrder")
    List<AttributeValue> findByAttributeTypeName(String typeName);
}
