import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../repositories/order_repository.dart';

class OrderProvider extends ChangeNotifier {
  final OrderRepository _orderRepository;

  List<Order> _myOrders = [];
  List<Order> _allOrders = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 0;
  int _adminCurrentPage = 0;
  bool _hasMore = true;
  bool _adminHasMore = true;

  // Filter state
  DateTime? _startDate;
  DateTime? _endDate;
  String? _statusFilter;
  int _totalElements = 0;

  OrderProvider(this._orderRepository);

  List<Order> get myOrders => List.unmodifiable(_myOrders);
  List<Order> get allOrders => List.unmodifiable(_allOrders);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  bool get hasMore => _hasMore;
  bool get adminHasMore => _adminHasMore;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  String? get statusFilter => _statusFilter;
  int get totalElements => _totalElements;

  Future<Order?> createOrder(List<CartItem> items, {double taxRate = 0.0}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final order = await _orderRepository.createOrder(items, taxRate: taxRate);
      _myOrders.insert(0, order);
      _isLoading = false;
      notifyListeners();
      return order;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> loadMyOrders({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 0;
      _hasMore = true;
    }

    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _orderRepository.getMyOrders(page: 0);
      _myOrders = response.content;
      _currentPage = 0;
      _hasMore = !response.isLast;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreMyOrders() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final response = await _orderRepository.getMyOrders(page: _currentPage + 1);
      _myOrders.addAll(response.content);
      _currentPage = response.currentPage;
      _hasMore = !response.isLast;
      _isLoadingMore = false;
      notifyListeners();
    } catch (e) {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> loadAllOrders({bool refresh = false}) async {
    if (refresh) {
      _adminCurrentPage = 0;
      _adminHasMore = true;
    }

    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _orderRepository.getAllOrders(
        page: 0,
        startDate: _startDate,
        endDate: _endDate,
        status: _statusFilter,
      );
      _allOrders = response.content;
      _adminCurrentPage = 0;
      _adminHasMore = !response.isLast;
      _totalElements = response.totalElements;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreAllOrders() async {
    if (_isLoadingMore || !_adminHasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final response = await _orderRepository.getAllOrders(
        page: _adminCurrentPage + 1,
        startDate: _startDate,
        endDate: _endDate,
        status: _statusFilter,
      );
      _allOrders.addAll(response.content);
      _adminCurrentPage = response.currentPage;
      _adminHasMore = !response.isLast;
      _totalElements = response.totalElements;
      _isLoadingMore = false;
      notifyListeners();
    } catch (e) {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  void setDateRange(DateTime? start, DateTime? end) {
    _startDate = start;
    _endDate = end;
    notifyListeners();
  }

  void setStatusFilter(String? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void clearFilters() {
    _startDate = null;
    _endDate = null;
    _statusFilter = null;
    notifyListeners();
  }

  bool get hasActiveFilters => _startDate != null || _endDate != null || _statusFilter != null;

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> updateOrderStatus(
    int orderId,
    String status, {
    String? cancellationReason,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedOrder = await _orderRepository.updateOrderStatus(
        orderId,
        status,
        cancellationReason: cancellationReason,
      );

      // Update the order in the allOrders list
      final index = _allOrders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _allOrders[index] = updatedOrder;
      }

      // Also update in myOrders if present
      final myIndex = _myOrders.indexWhere((o) => o.id == orderId);
      if (myIndex != -1) {
        _myOrders[myIndex] = updatedOrder;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Order? getOrderById(int orderId) {
    return _allOrders.cast<Order?>().firstWhere(
          (o) => o?.id == orderId,
          orElse: () => null,
        );
  }
}
