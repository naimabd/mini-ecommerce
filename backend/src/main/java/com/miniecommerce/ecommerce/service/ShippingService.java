package com.miniecommerce.ecommerce.service;

import com.miniecommerce.ecommerce.dto.ShipmentRequest;
import com.miniecommerce.ecommerce.dto.ShipmentResponse;
import com.miniecommerce.ecommerce.dto.ShippingMethodRequest;
import com.miniecommerce.ecommerce.dto.ShippingMethodResponse;
import com.miniecommerce.ecommerce.exception.BadRequestException;
import com.miniecommerce.ecommerce.exception.ResourceNotFoundException;
import com.miniecommerce.ecommerce.model.*;
import com.miniecommerce.ecommerce.repository.AddressRepository;
import com.miniecommerce.ecommerce.repository.OrderRepository;
import com.miniecommerce.ecommerce.repository.ShipmentRepository;
import com.miniecommerce.ecommerce.repository.ShippingMethodRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ShippingService {

    private final ShippingMethodRepository shippingMethodRepository;
    private final ShipmentRepository shipmentRepository;
    private final OrderRepository orderRepository;
    private final AddressRepository addressRepository;

    // Shipping Methods
    public List<ShippingMethodResponse> getActiveShippingMethods() {
        return shippingMethodRepository.findByIsActiveTrueOrderByPriceAsc()
                .stream()
                .map(ShippingMethodResponse::fromEntity)
                .collect(Collectors.toList());
    }

    public List<ShippingMethodResponse> getAllShippingMethods() {
        return shippingMethodRepository.findAll()
                .stream()
                .map(ShippingMethodResponse::fromEntity)
                .collect(Collectors.toList());
    }

    public ShippingMethodResponse getShippingMethod(Long id) {
        ShippingMethod method = shippingMethodRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Shipping method not found"));
        return ShippingMethodResponse.fromEntity(method);
    }

    @Transactional
    public ShippingMethodResponse createShippingMethod(ShippingMethodRequest request) {
        if (shippingMethodRepository.existsByNameIgnoreCase(request.getName())) {
            throw new BadRequestException("Shipping method with this name already exists");
        }

        ShippingMethod method = ShippingMethod.builder()
                .name(request.getName())
                .description(request.getDescription())
                .price(request.getPrice())
                .estimatedDaysMin(request.getEstimatedDaysMin())
                .estimatedDaysMax(request.getEstimatedDaysMax())
                .isActive(request.getIsActive())
                .build();

        ShippingMethod saved = shippingMethodRepository.save(method);
        return ShippingMethodResponse.fromEntity(saved);
    }

    @Transactional
    public ShippingMethodResponse updateShippingMethod(Long id, ShippingMethodRequest request) {
        ShippingMethod method = shippingMethodRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Shipping method not found"));

        if (!method.getName().equalsIgnoreCase(request.getName())) {
            if (shippingMethodRepository.existsByNameIgnoreCase(request.getName())) {
                throw new BadRequestException("Shipping method with this name already exists");
            }
        }

        method.setName(request.getName());
        method.setDescription(request.getDescription());
        method.setPrice(request.getPrice());
        method.setEstimatedDaysMin(request.getEstimatedDaysMin());
        method.setEstimatedDaysMax(request.getEstimatedDaysMax());
        method.setIsActive(request.getIsActive());

        ShippingMethod saved = shippingMethodRepository.save(method);
        return ShippingMethodResponse.fromEntity(saved);
    }

    @Transactional
    public void deleteShippingMethod(Long id) {
        ShippingMethod method = shippingMethodRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Shipping method not found"));
        method.setIsActive(false);
        shippingMethodRepository.save(method);
    }

    // Shipments
    public ShipmentResponse getShipment(Long orderId) {
        Shipment shipment = shipmentRepository.findByOrderId(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Shipment not found"));
        return ShipmentResponse.fromEntity(shipment);
    }

    public ShipmentResponse getShipmentByTracking(String trackingNumber) {
        Shipment shipment = shipmentRepository.findByTrackingNumber(trackingNumber)
                .orElseThrow(() -> new ResourceNotFoundException("Shipment not found"));
        return ShipmentResponse.fromEntity(shipment);
    }

    public Page<ShipmentResponse> getShipmentsByStatus(ShipmentStatus status, Pageable pageable) {
        return shipmentRepository.findByStatus(status, pageable)
                .map(ShipmentResponse::fromEntity);
    }

    @Transactional
    public ShipmentResponse createShipment(ShipmentRequest request) {
        Order order = orderRepository.findById(request.getOrderId())
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));

        if (shipmentRepository.findByOrderId(request.getOrderId()).isPresent()) {
            throw new BadRequestException("Shipment already exists for this order");
        }

        ShippingMethod method = shippingMethodRepository.findById(request.getShippingMethodId())
                .orElseThrow(() -> new ResourceNotFoundException("Shipping method not found"));

        Address address = addressRepository.findById(request.getShippingAddressId())
                .orElseThrow(() -> new ResourceNotFoundException("Address not found"));

        LocalDateTime estimatedDelivery = null;
        if (method.getEstimatedDaysMax() != null) {
            estimatedDelivery = LocalDateTime.now().plusDays(method.getEstimatedDaysMax());
        }

        Shipment shipment = Shipment.builder()
                .order(order)
                .shippingMethod(method)
                .shippingAddress(address)
                .trackingNumber(request.getTrackingNumber())
                .carrier(request.getCarrier())
                .status(request.getStatus())
                .estimatedDelivery(estimatedDelivery)
                .build();

        Shipment saved = shipmentRepository.save(shipment);
        return ShipmentResponse.fromEntity(saved);
    }

    @Transactional
    public ShipmentResponse updateShipmentStatus(Long shipmentId, ShipmentStatus status) {
        Shipment shipment = shipmentRepository.findById(shipmentId)
                .orElseThrow(() -> new ResourceNotFoundException("Shipment not found"));

        shipment.setStatus(status);

        if (status == ShipmentStatus.SHIPPED) {
            shipment.setShippedAt(LocalDateTime.now());
            // Update order status
            Order order = shipment.getOrder();
            order.updateStatus(OrderStatus.SHIPPED);
            orderRepository.save(order);
        } else if (status == ShipmentStatus.DELIVERED) {
            shipment.setDeliveredAt(LocalDateTime.now());
            // Update order status
            Order order = shipment.getOrder();
            order.updateStatus(OrderStatus.DELIVERED);
            orderRepository.save(order);
        }

        Shipment saved = shipmentRepository.save(shipment);
        return ShipmentResponse.fromEntity(saved);
    }

    @Transactional
    public ShipmentResponse updateTrackingInfo(Long shipmentId, String trackingNumber, String carrier) {
        Shipment shipment = shipmentRepository.findById(shipmentId)
                .orElseThrow(() -> new ResourceNotFoundException("Shipment not found"));

        shipment.setTrackingNumber(trackingNumber);
        shipment.setCarrier(carrier);

        Shipment saved = shipmentRepository.save(shipment);
        return ShipmentResponse.fromEntity(saved);
    }
}
