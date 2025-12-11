import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/product.dart';

class WishlistProvider extends ChangeNotifier {
  static const String _boxName = 'wishlist';

  List<Product> _items = [];
  bool _isInitialized = false;

  List<Product> get items => List.unmodifiable(_items);
  int get itemCount => _items.length;
  bool get isEmpty => _items.isEmpty;

  Future<void> init() async {
    if (_isInitialized) return;
    await _loadFromStorage();
    _isInitialized = true;
  }

  Future<void> _loadFromStorage() async {
    try {
      final box = await Hive.openBox<Map>(_boxName);
      _items = box.values
          .map((map) => Product.fromJson(Map<String, dynamic>.from(map)))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading wishlist: $e');
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final box = await Hive.openBox<Map>(_boxName);
      await box.clear();
      for (int i = 0; i < _items.length; i++) {
        await box.put(i, _items[i].toJson());
      }
    } catch (e) {
      debugPrint('Error saving wishlist: $e');
    }
  }

  bool isInWishlist(int productId) {
    return _items.any((item) => item.id == productId);
  }

  void toggleWishlist(Product product) {
    if (isInWishlist(product.id)) {
      removeFromWishlist(product.id);
    } else {
      addToWishlist(product);
    }
  }

  void addToWishlist(Product product) {
    if (!isInWishlist(product.id)) {
      _items.add(product);
      _saveToStorage();
      notifyListeners();
    }
  }

  void removeFromWishlist(int productId) {
    _items.removeWhere((item) => item.id == productId);
    _saveToStorage();
    notifyListeners();
  }

  void clearWishlist() {
    _items.clear();
    _saveToStorage();
    notifyListeners();
  }
}
