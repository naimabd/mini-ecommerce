import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import 'api_service.dart';
import 'product_repository.dart';

class OrderRepository {
  final ApiService _apiService;

  OrderRepository(this._apiService);

  Future<Order> createOrder(List<CartItem> items, {double taxRate = 0.0}) async {
    try {
      final response = await _apiService.post(
        ApiConfig.orders,
        data: {
          'items': items.map((e) => e.toOrderItem()).toList(),
          'taxRate': taxRate,
        },
      );
      return Order.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<PaginatedResponse<Order>> getMyOrders({
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await _apiService.get(
        ApiConfig.myOrders,
        queryParameters: {'page': page, 'size': size},
      );

      final data = response.data;
      final orders = (data['content'] as List)
          .map((e) => Order.fromJson(e))
          .toList();

      return PaginatedResponse(
        content: orders,
        totalPages: data['totalPages'] ?? 1,
        totalElements: data['totalElements'] ?? orders.length,
        currentPage: data['number'] ?? page,
        isLast: data['last'] ?? true,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<PaginatedResponse<Order>> getAllOrders({
    int page = 0,
    int size = 20,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'size': size,
      };

      if (startDate != null) {
        // Format: 2024-12-11T00:00:00 (without milliseconds and Z suffix)
        queryParams['startDate'] = _formatDateTime(startDate);
      }
      if (endDate != null) {
        queryParams['endDate'] = _formatDateTime(endDate);
      }
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }

      final response = await _apiService.get(
        ApiConfig.adminOrders,
        queryParameters: queryParams,
      );

      final data = response.data;
      final orders = (data['content'] as List)
          .map((e) => Order.fromJson(e))
          .toList();

      return PaginatedResponse(
        content: orders,
        totalPages: data['totalPages'] ?? 1,
        totalElements: data['totalElements'] ?? orders.length,
        currentPage: data['number'] ?? page,
        isLast: data['last'] ?? true,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Order> updateOrderStatus(
    int orderId,
    String status, {
    String? cancellationReason,
  }) async {
    try {
      final data = <String, dynamic>{
        'status': status,
      };
      if (cancellationReason != null) {
        data['cancellationReason'] = cancellationReason;
      }

      final response = await _apiService.put(
        '${ApiConfig.adminOrders}/$orderId/status',
        data: data,
      );
      return Order.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Order> getOrderById(int orderId) async {
    try {
      final response = await _apiService.get(
        '${ApiConfig.adminOrders}/$orderId',
      );
      return Order.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _formatDateTime(DateTime dateTime) {
    // Format as ISO8601 without milliseconds: 2024-12-11T00:00:00
    final utc = dateTime.toUtc();
    return '${utc.year.toString().padLeft(4, '0')}-'
        '${utc.month.toString().padLeft(2, '0')}-'
        '${utc.day.toString().padLeft(2, '0')}T'
        '${utc.hour.toString().padLeft(2, '0')}:'
        '${utc.minute.toString().padLeft(2, '0')}:'
        '${utc.second.toString().padLeft(2, '0')}';
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map && data.containsKey('message')) {
        return data['message'];
      }
      if (e.response!.statusCode == 409) {
        return 'Insufficient stock for one or more items';
      }
      if (e.response!.statusCode == 400) {
        return 'Invalid status transition';
      }
    }
    return 'Failed to process order';
  }
}
