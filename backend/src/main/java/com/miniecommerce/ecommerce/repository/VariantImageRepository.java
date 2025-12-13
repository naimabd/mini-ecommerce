package com.miniecommerce.ecommerce.repository;

import com.miniecommerce.ecommerce.model.VariantImage;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface VariantImageRepository extends JpaRepository<VariantImage, Long> {

    List<VariantImage> findByVariantIdOrderBySortOrderAsc(Long variantId);

    Optional<VariantImage> findByVariantIdAndIsPrimaryTrue(Long variantId);

    @Modifying
    @Query("UPDATE VariantImage vi SET vi.isPrimary = false WHERE vi.variant.id = :variantId")
    void clearPrimaryForVariant(Long variantId);

    @Modifying
    @Query("DELETE FROM VariantImage vi WHERE vi.variant.id = :variantId")
    void deleteAllByVariantId(Long variantId);

    int countByVariantId(Long variantId);
}
