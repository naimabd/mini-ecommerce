import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/product_variant.dart';

class CartProvider extends ChangeNotifier {
  List<CartItem> _items = [];
  double _taxRate = 0.10; // 10% tax

  List<CartItem> get items => List.unmodifiable(_items);
  double get taxRate => _taxRate;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal {
    return _items.fold(0.0, (sum, item) => sum + item.itemTotal);
  }

  double get taxAmount {
    return (subtotal * _taxRate * 100).round() / 100;
  }

  double get total {
    return ((subtotal + taxAmount) * 100).round() / 100;
  }

  bool get isEmpty => _items.isEmpty;

  CartProvider() {
    _loadCart();
  }

  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString('cart');
    if (cartJson != null) {
      final List<dynamic> decoded = jsonDecode(cartJson);
      _items = decoded.map((e) => CartItem.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cart', jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  void setTaxRate(double rate) {
    _taxRate = rate;
    notifyListeners();
  }

  /// Check if a product (without variant) can be added to cart
  bool canAddToCart(Product product) {
    if (product.isOutOfStock) return false;
    final existingItem = _findItem(product.id, null);
    if (existingItem != null) {
      return existingItem.quantity < product.totalStock;
    }
    return true;
  }

  /// Check if a product variant can be added to cart
  bool canAddVariantToCart(Product product, ProductVariant variant) {
    if (variant.isOutOfStock) return false;
    final existingItem = _findItem(product.id, variant.id);
    if (existingItem != null) {
      return existingItem.quantity < variant.stock;
    }
    return true;
  }

  /// Add product without variant to cart
  void addToCart(Product product, {int quantity = 1}) {
    if (!canAddToCart(product)) return;

    final existingIndex = _findItemIndex(product.id, null);

    if (existingIndex >= 0) {
      final existingItem = _items[existingIndex];
      final newQuantity = (existingItem.quantity + quantity).clamp(1, product.totalStock);
      _items[existingIndex] = existingItem.copyWith(
        quantity: newQuantity,
        availableStock: product.totalStock,
      );
    } else {
      _items.add(CartItem.fromProduct(product, quantity.clamp(1, product.totalStock)));
    }

    _saveCart();
    notifyListeners();
  }

  /// Add product with variant to cart
  void addVariantToCart(Product product, ProductVariant variant, {int quantity = 1}) {
    if (!canAddVariantToCart(product, variant)) return;

    final existingIndex = _findItemIndex(product.id, variant.id);

    if (existingIndex >= 0) {
      final existingItem = _items[existingIndex];
      final newQuantity = (existingItem.quantity + quantity).clamp(1, variant.stock);
      _items[existingIndex] = existingItem.copyWith(
        quantity: newQuantity,
        availableStock: variant.stock,
      );
    } else {
      _items.add(CartItem.fromProductVariant(
        product,
        variant,
        quantity.clamp(1, variant.stock),
      ));
    }

    _saveCart();
    notifyListeners();
  }

  /// Remove item by cart key
  void removeFromCartByKey(String cartKey) {
    _items.removeWhere((item) => item.cartKey == cartKey);
    _saveCart();
    notifyListeners();
  }

  /// Remove item by product and variant ID
  void removeFromCart(int productId, {int? variantId}) {
    _items.removeWhere((item) =>
        item.productId == productId && item.variantId == variantId);
    _saveCart();
    notifyListeners();
  }

  /// Update quantity by cart key
  void updateQuantityByKey(String cartKey, int quantity) {
    final index = _items.indexWhere((item) => item.cartKey == cartKey);
    if (index >= 0) {
      final item = _items[index];
      if (quantity <= 0) {
        removeFromCartByKey(cartKey);
      } else {
        final newQuantity = quantity.clamp(1, item.availableStock);
        _items[index] = item.copyWith(quantity: newQuantity);
        _saveCart();
        notifyListeners();
      }
    }
  }

  /// Update quantity by product and variant ID
  void updateQuantity(int productId, int quantity, {int? variantId}) {
    final index = _findItemIndex(productId, variantId);
    if (index >= 0) {
      final item = _items[index];
      if (quantity <= 0) {
        removeFromCart(productId, variantId: variantId);
      } else {
        final newQuantity = quantity.clamp(1, item.availableStock);
        _items[index] = item.copyWith(quantity: newQuantity);
        _saveCart();
        notifyListeners();
      }
    }
  }

  /// Increment quantity by cart key
  void incrementQuantityByKey(String cartKey) {
    final index = _items.indexWhere((item) => item.cartKey == cartKey);
    if (index >= 0) {
      final item = _items[index];
      if (item.quantity < item.availableStock) {
        _items[index] = item.copyWith(quantity: item.quantity + 1);
        _saveCart();
        notifyListeners();
      }
    }
  }

  /// Decrement quantity by cart key
  void decrementQuantityByKey(String cartKey) {
    final index = _items.indexWhere((item) => item.cartKey == cartKey);
    if (index >= 0) {
      final item = _items[index];
      if (item.quantity > 1) {
        _items[index] = item.copyWith(quantity: item.quantity - 1);
        _saveCart();
        notifyListeners();
      } else {
        removeFromCartByKey(cartKey);
      }
    }
  }

  void incrementQuantity(int productId, {int? variantId}) {
    final index = _findItemIndex(productId, variantId);
    if (index >= 0) {
      final item = _items[index];
      if (item.quantity < item.availableStock) {
        _items[index] = item.copyWith(quantity: item.quantity + 1);
        _saveCart();
        notifyListeners();
      }
    }
  }

  void decrementQuantity(int productId, {int? variantId}) {
    final index = _findItemIndex(productId, variantId);
    if (index >= 0) {
      final item = _items[index];
      if (item.quantity > 1) {
        _items[index] = item.copyWith(quantity: item.quantity - 1);
        _saveCart();
        notifyListeners();
      } else {
        removeFromCart(productId, variantId: variantId);
      }
    }
  }

  void clearCart() {
    _items.clear();
    _saveCart();
    notifyListeners();
  }

  /// Get quantity in cart for a product (without variant)
  int getQuantityInCart(int productId, {int? variantId}) {
    final item = _findItem(productId, variantId);
    return item?.quantity ?? 0;
  }

  /// Get total quantity for all variants of a product
  int getTotalQuantityForProduct(int productId) {
    return _items
        .where((item) => item.productId == productId)
        .fold(0, (sum, item) => sum + item.quantity);
  }

  /// Find item by product and variant ID
  CartItem? _findItem(int productId, int? variantId) {
    try {
      return _items.firstWhere((item) =>
          item.productId == productId && item.variantId == variantId);
    } catch (_) {
      return null;
    }
  }

  /// Find item index by product and variant ID
  int _findItemIndex(int productId, int? variantId) {
    return _items.indexWhere((item) =>
        item.productId == productId && item.variantId == variantId);
  }
}
