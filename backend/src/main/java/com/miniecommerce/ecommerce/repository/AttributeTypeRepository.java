package com.miniecommerce.ecommerce.repository;

import com.miniecommerce.ecommerce.model.AttributeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AttributeTypeRepository extends JpaRepository<AttributeType, Long> {

    List<AttributeType> findByIsActiveTrueOrderBySortOrderAsc();

    Optional<AttributeType> findByNameIgnoreCase(String name);

    boolean existsByNameIgnoreCase(String name);

    @Query("SELECT at FROM AttributeType at LEFT JOIN FETCH at.values WHERE at.isActive = true ORDER BY at.sortOrder")
    List<AttributeType> findAllWithValues();

    @Query("SELECT at FROM AttributeType at LEFT JOIN FETCH at.values v WHERE at.id = :id AND (v IS NULL OR v.isActive = true)")
    Optional<AttributeType> findByIdWithActiveValues(Long id);
}
