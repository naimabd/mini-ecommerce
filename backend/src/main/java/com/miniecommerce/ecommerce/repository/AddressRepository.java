package com.miniecommerce.ecommerce.repository;

import com.miniecommerce.ecommerce.model.Address;
import com.miniecommerce.ecommerce.model.AddressType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AddressRepository extends JpaRepository<Address, Long> {

    List<Address> findByUserIdOrderByIsDefaultDescCreatedAtDesc(Long userId);

    List<Address> findByUserIdAndType(Long userId, AddressType type);

    Optional<Address> findByIdAndUserId(Long id, Long userId);

    Optional<Address> findByUserIdAndIsDefaultTrue(Long userId);

    Optional<Address> findByUserIdAndTypeAndIsDefaultTrue(Long userId, AddressType type);

    @Modifying
    @Query("UPDATE Address a SET a.isDefault = false WHERE a.user.id = :userId AND a.id != :addressId")
    void clearDefaultForUser(Long userId, Long addressId);

    long countByUserId(Long userId);
}
