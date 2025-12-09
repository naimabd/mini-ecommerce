package com.miniecommerce.ecommerce.repository;

import com.miniecommerce.ecommerce.model.Category;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CategoryRepository extends JpaRepository<Category, Long> {

    List<Category> findByParentIsNullAndIsActiveTrueOrderBySortOrderAsc();

    List<Category> findByParentIdAndIsActiveTrueOrderBySortOrderAsc(Long parentId);

    List<Category> findByIsActiveTrueOrderBySortOrderAsc();

    Optional<Category> findByNameIgnoreCase(String name);

    @Query("SELECT c FROM Category c LEFT JOIN FETCH c.children WHERE c.parent IS NULL AND c.isActive = true ORDER BY c.sortOrder")
    List<Category> findAllRootCategoriesWithChildren();

    @Query("SELECT c FROM Category c WHERE c.isActive = true AND LOWER(c.name) LIKE LOWER(CONCAT('%', :query, '%'))")
    List<Category> searchByName(String query);

    boolean existsByNameIgnoreCaseAndParentId(String name, Long parentId);
}
