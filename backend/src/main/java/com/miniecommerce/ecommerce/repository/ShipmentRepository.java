package com.miniecommerce.ecommerce.repository;

import com.miniecommerce.ecommerce.model.Shipment;
import com.miniecommerce.ecommerce.model.ShipmentStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ShipmentRepository extends JpaRepository<Shipment, Long> {

    Optional<Shipment> findByOrderId(Long orderId);

    Optional<Shipment> findByTrackingNumber(String trackingNumber);

    Page<Shipment> findByStatus(ShipmentStatus status, Pageable pageable);

    @Query("SELECT s FROM Shipment s WHERE s.order.user.id = :userId ORDER BY s.createdAt DESC")
    Page<Shipment> findByUserId(Long userId, Pageable pageable);

    List<Shipment> findByStatusIn(List<ShipmentStatus> statuses);

    @Query("SELECT COUNT(s) FROM Shipment s WHERE s.status = :status")
    long countByStatus(ShipmentStatus status);
}
