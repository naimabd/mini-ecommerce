package com.miniecommerce.ecommerce.repository;

import com.miniecommerce.ecommerce.model.VariantAttributeValue;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface VariantAttributeValueRepository extends JpaRepository<VariantAttributeValue, VariantAttributeValue.VariantAttributeValueId> {

    @Query("SELECT vav FROM VariantAttributeValue vav " +
           "JOIN FETCH vav.attributeValue av " +
           "JOIN FETCH av.attributeType " +
           "WHERE vav.variant.id = :variantId")
    List<VariantAttributeValue> findByVariantIdWithDetails(Long variantId);

    @Query("SELECT vav.variant.id FROM VariantAttributeValue vav WHERE vav.attributeValue.id = :attributeValueId")
    List<Long> findVariantIdsByAttributeValueId(Long attributeValueId);

    @Modifying
    @Query("DELETE FROM VariantAttributeValue vav WHERE vav.variant.id = :variantId")
    void deleteAllByVariantId(Long variantId);

    @Query("SELECT COUNT(vav) FROM VariantAttributeValue vav WHERE vav.variant.id = :variantId")
    int countByVariantId(Long variantId);
}
