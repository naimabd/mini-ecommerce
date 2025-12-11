import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/product_variant.dart';
import '../models/category.dart' as models;
import '../models/banner.dart' as models;
import '../models/brand.dart';
import '../repositories/product_repository.dart';

enum SortOption {
  popular,
  newest,
  priceLowToHigh,
  priceHighToLow,
}

class ProductProvider extends ChangeNotifier {
  final ProductRepository _productRepository;

  List<Product> _products = [];
  List<Product> _lowStockProducts = [];
  List<Product> _newProducts = [];
  final Map<int, Product> _productDetails = {}; // Cache for product details with variants
  List<models.Category> _categories = [];
  List<models.Banner> _banners = [];
  List<Brand> _brands = [];
  bool _isLoading = false;
  bool _isLoadingProductDetail = false;
  bool _isLoadingMore = false;
  bool _isLoadingNewProducts = false;
  bool _isLoadingMoreNewProducts = false;
  String? _error;
  int _currentPage = 0;
  int _newProductsPage = 0;
  bool _hasMore = true;
  bool _hasMoreNewProducts = true;
  String? _searchQuery;

  // Admin products state
  List<Product> _adminProducts = [];
  bool _isLoadingAdminProducts = false;
  bool _isLoadingMoreAdminProducts = false;
  int _adminProductsPage = 0;
  bool _hasMoreAdminProducts = true;
  int _adminProductsTotal = 0;
  String? _adminSearch;
  int? _adminCategoryId;
  int? _adminBrandId;
  String? _adminStockStatus;

  // Filter state
  String? _selectedCategoryName;
  String? _selectedBrandName;
  int? _selectedCategoryId;
  int? _selectedBrandId;
  double _minPrice = 0;
  double _maxPrice = 1000;
  bool _inStockOnly = false;
  SortOption _sortOption = SortOption.popular;

  ProductProvider(this._productRepository);

  List<Product> get products => List.unmodifiable(_products);
  List<Product> get lowStockProducts => List.unmodifiable(_lowStockProducts);
  List<Product> get newProducts => List.unmodifiable(_newProducts);
  List<models.Category> get categories => List.unmodifiable(_categories);
  List<models.Banner> get banners => List.unmodifiable(_banners);
  List<Brand> get brands => List.unmodifiable(_brands);
  bool get isLoading => _isLoading;
  bool get isLoadingProductDetail => _isLoadingProductDetail;
  bool get isLoadingMore => _isLoadingMore;
  bool get isLoadingNewProducts => _isLoadingNewProducts;
  bool get isLoadingMoreNewProducts => _isLoadingMoreNewProducts;
  String? get error => _error;
  bool get hasMore => _hasMore;
  bool get hasMoreNewProducts => _hasMoreNewProducts;
  String? get searchQuery => _searchQuery;

  // Admin products getters
  List<Product> get adminProducts => List.unmodifiable(_adminProducts);
  bool get isLoadingAdminProducts => _isLoadingAdminProducts;
  bool get isLoadingMoreAdminProducts => _isLoadingMoreAdminProducts;
  bool get hasMoreAdminProducts => _hasMoreAdminProducts;
  int get adminProductsTotal => _adminProductsTotal;
  String? get adminSearch => _adminSearch;
  int? get adminCategoryId => _adminCategoryId;
  int? get adminBrandId => _adminBrandId;
  String? get adminStockStatus => _adminStockStatus;

  // Filter getters
  String? get selectedCategoryName => _selectedCategoryName;
  String? get selectedBrandName => _selectedBrandName;
  int? get selectedCategoryId => _selectedCategoryId;
  int? get selectedBrandId => _selectedBrandId;
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;
  bool get inStockOnly => _inStockOnly;
  SortOption get sortOption => _sortOption;

  /// Get filtered and sorted products
  List<Product> get filteredProducts {
    List<Product> result = List.from(_products);

    // Apply category filter
    if (_selectedCategoryName != null && _selectedCategoryName != 'All') {
      result = result.where((p) => p.categoryName == _selectedCategoryName).toList();
    }

    // Apply brand filter
    if (_selectedBrandName != null && _selectedBrandName != 'All') {
      result = result.where((p) => p.brandName == _selectedBrandName).toList();
    }

    // Apply price filter
    result = result.where((p) => p.price >= _minPrice && p.price <= _maxPrice).toList();

    // Apply in-stock filter
    if (_inStockOnly) {
      result = result.where((p) => !p.isOutOfStock).toList();
    }

    // Apply sorting
    switch (_sortOption) {
      case SortOption.newest:
        result.sort((a, b) {
          if (a.createdAt == null && b.createdAt == null) return 0;
          if (a.createdAt == null) return 1;
          if (b.createdAt == null) return -1;
          return b.createdAt!.compareTo(a.createdAt!);
        });
        break;
      case SortOption.priceLowToHigh:
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceHighToLow:
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.popular:
        // Sort by review count or rating for "popular"
        result.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
        break;
    }

    return result;
  }

  /// Get unique category names from products (when backend categories API doesn't work)
  List<String> get productCategories {
    final categoryNames = _products
        .where((p) => p.categoryName != null)
        .map((p) => p.categoryName!)
        .toSet()
        .toList();
    categoryNames.sort();
    return ['All', ...categoryNames];
  }

  /// Get unique brand names from products
  List<String> get productBrands {
    final brandNames = _products
        .where((p) => p.brandName != null)
        .map((p) => p.brandName!)
        .toSet()
        .toList();
    brandNames.sort();
    return ['All', ...brandNames];
  }

  /// Get the max price from products
  double get maxProductPrice {
    if (_products.isEmpty) return 1000;
    return _products.map((p) => p.price).reduce((a, b) => a > b ? a : b);
  }

  /// Get product count for a specific category
  int getProductCountForCategory(String categoryName) {
    if (categoryName == 'All') return _products.length;
    return _products.where((p) => p.categoryName == categoryName).length;
  }

  /// Get product count for a specific brand
  int getProductCountForBrand(String brandName) {
    if (brandName == 'All') return _products.length;
    return _products.where((p) => p.brandName == brandName).length;
  }

  // Filter setters - now use server-side filtering
  void setCategory(String? categoryName) {
    _selectedCategoryName = categoryName == 'All' ? null : categoryName;
    // Find category ID from categories list
    if (categoryName == null || categoryName == 'All') {
      _selectedCategoryId = null;
    } else {
      final category = _categories.firstWhere(
        (c) => c.name == categoryName,
        orElse: () => models.Category(id: 0, name: ''),
      );
      _selectedCategoryId = category.id != 0 ? category.id : null;
    }
    loadProducts(refresh: true);
  }

  void setBrand(String? brandName) {
    _selectedBrandName = brandName == 'All' ? null : brandName;
    // Find brand ID from brands list
    if (brandName == null || brandName == 'All') {
      _selectedBrandId = null;
    } else {
      final brand = _brands.firstWhere(
        (b) => b.name == brandName,
        orElse: () => Brand(id: 0, name: ''),
      );
      _selectedBrandId = brand.id != 0 ? brand.id : null;
    }
    loadProducts(refresh: true);
  }

  void setCategoryById(int? categoryId) {
    _selectedCategoryId = categoryId;
    if (categoryId == null) {
      _selectedCategoryName = null;
    } else {
      final category = _categories.firstWhere(
        (c) => c.id == categoryId,
        orElse: () => models.Category(id: 0, name: ''),
      );
      _selectedCategoryName = category.id != 0 ? category.name : null;
    }
    loadProducts(refresh: true);
  }

  void setBrandById(int? brandId) {
    _selectedBrandId = brandId;
    if (brandId == null) {
      _selectedBrandName = null;
    } else {
      final brand = _brands.firstWhere(
        (b) => b.id == brandId,
        orElse: () => Brand(id: 0, name: ''),
      );
      _selectedBrandName = brand.id != 0 ? brand.name : null;
    }
    loadProducts(refresh: true);
  }

  void setPriceRange(double min, double max) {
    _minPrice = min;
    _maxPrice = max;
    notifyListeners();
  }

  void setInStockOnly(bool value) {
    _inStockOnly = value;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategoryName = null;
    _selectedBrandName = null;
    _selectedCategoryId = null;
    _selectedBrandId = null;
    _minPrice = 0;
    _maxPrice = maxProductPrice;
    _inStockOnly = false;
    _sortOption = SortOption.popular;
    loadProducts(refresh: true);
  }

  Future<void> loadCategories() async {
    try {
      _categories = await _productRepository.getCategories();
      notifyListeners();
    } catch (e) {
      // Silently fail - categories will be extracted from products
      debugPrint('Failed to load categories: $e');
    }
  }

  Future<void> loadBanners() async {
    try {
      _banners = await _productRepository.getBanners();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load banners: $e');
    }
  }

  Future<void> loadBrands() async {
    try {
      _brands = await _productRepository.getBrands();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load brands: $e');
    }
  }

  Future<void> loadProducts({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 0;
      _hasMore = true;
    }

    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _productRepository.getProducts(
        page: 0,
        search: _searchQuery,
        categoryId: _selectedCategoryId,
        brandId: _selectedBrandId,
      );
      _products = response.content;
      _currentPage = 0;
      _hasMore = !response.isLast;

      // Update max price filter to match actual product prices
      if (_maxPrice == 1000 && _products.isNotEmpty) {
        _maxPrice = maxProductPrice;
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final response = await _productRepository.getProducts(
        page: _currentPage + 1,
        search: _searchQuery,
        categoryId: _selectedCategoryId,
        brandId: _selectedBrandId,
      );
      _products.addAll(response.content);
      _currentPage = response.currentPage;
      _hasMore = !response.isLast;
      _isLoadingMore = false;
      notifyListeners();
    } catch (e) {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> search(String query) async {
    _searchQuery = query.isEmpty ? null : query;
    await loadProducts(refresh: true);
  }

  void clearSearch() {
    _searchQuery = null;
    loadProducts(refresh: true);
  }

  // ============== Admin Products Methods ==============

  Future<void> loadAdminProducts({bool refresh = false}) async {
    if (refresh) {
      _adminProductsPage = 0;
      _hasMoreAdminProducts = true;
    }

    if (_isLoadingAdminProducts) return;

    _isLoadingAdminProducts = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _productRepository.getProducts(
        page: 0,
        search: _adminSearch,
        categoryId: _adminCategoryId,
        brandId: _adminBrandId,
        stockStatus: _adminStockStatus,
      );
      _adminProducts = response.content;
      _adminProductsPage = 0;
      _hasMoreAdminProducts = !response.isLast;
      _adminProductsTotal = response.totalElements;

      _isLoadingAdminProducts = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoadingAdminProducts = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreAdminProducts() async {
    if (_isLoadingMoreAdminProducts || !_hasMoreAdminProducts) return;

    _isLoadingMoreAdminProducts = true;
    notifyListeners();

    try {
      final response = await _productRepository.getProducts(
        page: _adminProductsPage + 1,
        search: _adminSearch,
        categoryId: _adminCategoryId,
        brandId: _adminBrandId,
        stockStatus: _adminStockStatus,
      );
      _adminProducts.addAll(response.content);
      _adminProductsPage = response.currentPage;
      _hasMoreAdminProducts = !response.isLast;
      _isLoadingMoreAdminProducts = false;
      notifyListeners();
    } catch (e) {
      _isLoadingMoreAdminProducts = false;
      notifyListeners();
    }
  }

  void setAdminFilters({
    String? search,
    int? categoryId,
    int? brandId,
    String? stockStatus,
  }) {
    _adminSearch = search?.isEmpty == true ? null : search;
    _adminCategoryId = categoryId;
    _adminBrandId = brandId;
    _adminStockStatus = stockStatus;
    loadAdminProducts(refresh: true);
  }

  void clearAdminFilters() {
    _adminSearch = null;
    _adminCategoryId = null;
    _adminBrandId = null;
    _adminStockStatus = null;
    loadAdminProducts(refresh: true);
  }

  Future<void> loadLowStockProducts() async {
    try {
      _lowStockProducts = await _productRepository.getLowStockProducts();
      notifyListeners();
    } catch (e) {
      // Handle error silently for admin view
    }
  }

  Future<void> loadNewProducts({bool refresh = false}) async {
    if (refresh) {
      _newProductsPage = 0;
      _hasMoreNewProducts = true;
    }

    if (_isLoadingNewProducts) return;

    _isLoadingNewProducts = true;
    notifyListeners();

    try {
      final response = await _productRepository.getProducts(
        page: 0,
        size: 10,
        filter: 'new',
      );
      _newProducts = response.content;
      _newProductsPage = 0;
      _hasMoreNewProducts = !response.isLast;

      _isLoadingNewProducts = false;
      notifyListeners();
    } catch (e) {
      _isLoadingNewProducts = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreNewProducts() async {
    if (_isLoadingMoreNewProducts || !_hasMoreNewProducts) return;

    _isLoadingMoreNewProducts = true;
    notifyListeners();

    try {
      final response = await _productRepository.getProducts(
        page: _newProductsPage + 1,
        size: 10,
        filter: 'new',
      );
      _newProducts.addAll(response.content);
      _newProductsPage = response.currentPage;
      _hasMoreNewProducts = !response.isLast;
      _isLoadingMoreNewProducts = false;
      notifyListeners();
    } catch (e) {
      _isLoadingMoreNewProducts = false;
      notifyListeners();
    }
  }

  Future<Product?> createProduct({
    required String name,
    String? description,
    required double price,
    double? compareAtPrice,
    required int stock,
    String? imageUrl,
    String? sku,
    int? categoryId,
    int? brandId,
    bool? isFeatured,
    bool? isOnSale,
    double? discountPercentage,
  }) async {
    try {
      final product = await _productRepository.createProduct(
        name: name,
        description: description,
        price: price,
        compareAtPrice: compareAtPrice,
        stock: stock,
        imageUrl: imageUrl,
        sku: sku,
        categoryId: categoryId,
        brandId: brandId,
        isFeatured: isFeatured,
        isOnSale: isOnSale,
        discountPercentage: discountPercentage,
      );
      _products.insert(0, product);
      notifyListeners();
      return product;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<Product?> updateProduct({
    required int id,
    required String name,
    String? description,
    required double price,
    double? compareAtPrice,
    required int stock,
    String? imageUrl,
    String? sku,
    int? categoryId,
    int? brandId,
    bool? isFeatured,
    bool? isActive,
    bool? isOnSale,
    double? discountPercentage,
  }) async {
    try {
      final product = await _productRepository.updateProduct(
        id: id,
        name: name,
        description: description,
        price: price,
        compareAtPrice: compareAtPrice,
        stock: stock,
        imageUrl: imageUrl,
        sku: sku,
        categoryId: categoryId,
        brandId: brandId,
        isFeatured: isFeatured,
        isActive: isActive,
        isOnSale: isOnSale,
        discountPercentage: discountPercentage,
      );
      // Update in lists
      final index = _products.indexWhere((p) => p.id == id);
      if (index != -1) {
        _products[index] = product;
      }
      final newIndex = _newProducts.indexWhere((p) => p.id == id);
      if (newIndex != -1) {
        _newProducts[newIndex] = product;
      }
      // Update cache
      _productDetails[id] = product;
      notifyListeners();
      return product;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteProduct(int id) async {
    try {
      await _productRepository.deleteProduct(id);
      // Remove from lists (soft delete - just remove from UI)
      _products.removeWhere((p) => p.id == id);
      _newProducts.removeWhere((p) => p.id == id);
      _lowStockProducts.removeWhere((p) => p.id == id);
      _productDetails.remove(id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Category CRUD
  Future<models.Category?> createCategory({
    required String name,
    String? description,
    String? imageUrl,
    int? parentId,
    int sortOrder = 0,
  }) async {
    try {
      final category = await _productRepository.createCategory(
        name: name,
        description: description,
        imageUrl: imageUrl,
        parentId: parentId,
        sortOrder: sortOrder,
      );
      _categories.add(category);
      notifyListeners();
      return category;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<models.Category?> updateCategory({
    required int id,
    required String name,
    String? description,
    String? imageUrl,
    int? parentId,
    int sortOrder = 0,
    bool isActive = true,
  }) async {
    try {
      final category = await _productRepository.updateCategory(
        id: id,
        name: name,
        description: description,
        imageUrl: imageUrl,
        parentId: parentId,
        sortOrder: sortOrder,
        isActive: isActive,
      );
      final index = _categories.indexWhere((c) => c.id == id);
      if (index != -1) {
        _categories[index] = category;
      }
      notifyListeners();
      return category;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteCategory(int id) async {
    try {
      await _productRepository.deleteCategory(id);
      _categories.removeWhere((c) => c.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Brand CRUD
  Future<Brand?> createBrand({
    required String name,
    String? logoUrl,
  }) async {
    try {
      final brand = await _productRepository.createBrand(
        name: name,
        logoUrl: logoUrl,
      );
      _brands.add(brand);
      notifyListeners();
      return brand;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<Brand?> updateBrand({
    required int id,
    required String name,
    String? logoUrl,
    bool isActive = true,
  }) async {
    try {
      final brand = await _productRepository.updateBrand(
        id: id,
        name: name,
        logoUrl: logoUrl,
        isActive: isActive,
      );
      final index = _brands.indexWhere((b) => b.id == id);
      if (index != -1) {
        _brands[index] = brand;
      }
      notifyListeners();
      return brand;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteBrand(int id) async {
    try {
      await _productRepository.deleteBrand(id);
      _brands.removeWhere((b) => b.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Banner CRUD (Admin)
  Future<void> loadAllBanners() async {
    try {
      _banners = await _productRepository.getAllBanners();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      debugPrint('Failed to load all banners: $e');
      notifyListeners();
    }
  }

  Future<models.Banner?> createBanner({
    required String title,
    String? subtitle,
    String? imageUrl,
    String? backgroundColor,
    String? textColor,
    String? linkType,
    String? linkValue,
    int sortOrder = 0,
    bool isActive = true,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final banner = await _productRepository.createBanner(
        title: title,
        subtitle: subtitle,
        imageUrl: imageUrl,
        backgroundColor: backgroundColor,
        textColor: textColor,
        linkType: linkType,
        linkValue: linkValue,
        sortOrder: sortOrder,
        isActive: isActive,
        startDate: startDate,
        endDate: endDate,
      );
      _banners.add(banner);
      notifyListeners();
      return banner;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<models.Banner?> updateBanner({
    required int id,
    required String title,
    String? subtitle,
    String? imageUrl,
    String? backgroundColor,
    String? textColor,
    String? linkType,
    String? linkValue,
    int sortOrder = 0,
    bool isActive = true,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final banner = await _productRepository.updateBanner(
        id: id,
        title: title,
        subtitle: subtitle,
        imageUrl: imageUrl,
        backgroundColor: backgroundColor,
        textColor: textColor,
        linkType: linkType,
        linkValue: linkValue,
        sortOrder: sortOrder,
        isActive: isActive,
        startDate: startDate,
        endDate: endDate,
      );
      final index = _banners.indexWhere((b) => b.id == id);
      if (index != -1) {
        _banners[index] = banner;
      }
      notifyListeners();
      return banner;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteBanner(int id) async {
    try {
      await _productRepository.deleteBanner(id);
      _banners.removeWhere((b) => b.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Get product by ID (from cache or list)
  Product? getProductById(int id) {
    // First check detailed cache
    if (_productDetails.containsKey(id)) {
      return _productDetails[id];
    }
    // Then check products list
    return _products.where((p) => p.id == id).firstOrNull ??
        _newProducts.where((p) => p.id == id).firstOrNull;
  }

  /// Fetch product details with variants from API
  Future<Product?> fetchProductDetails(int id) async {
    // Return cached if available
    if (_productDetails.containsKey(id)) {
      return _productDetails[id];
    }

    _isLoadingProductDetail = true;
    notifyListeners();

    try {
      final product = await _productRepository.getProductById(id);
      _productDetails[id] = product;
      _isLoadingProductDetail = false;
      notifyListeners();
      return product;
    } catch (e) {
      _error = e.toString();
      _isLoadingProductDetail = false;
      notifyListeners();
      return null;
    }
  }

  /// Clear product details cache (useful when product is updated)
  void clearProductDetailsCache([int? productId]) {
    if (productId != null) {
      _productDetails.remove(productId);
    } else {
      _productDetails.clear();
    }
    notifyListeners();
  }

  // ============== Variant CRUD ==============

  Future<List<ProductVariant>> getVariants(int productId) async {
    try {
      return await _productRepository.getVariants(productId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<ProductVariant?> createVariant({
    required int productId,
    required String name,
    String? sku,
    double? price,
    double priceAdjustment = 0,
    int stock = 0,
    bool isActive = true,
    List<int>? attributeValueIds,
    String? imageUrl,
  }) async {
    try {
      final variant = await _productRepository.createVariant(
        productId: productId,
        name: name,
        sku: sku,
        price: price,
        priceAdjustment: priceAdjustment,
        stock: stock,
        isActive: isActive,
        attributeValueIds: attributeValueIds,
        imageUrl: imageUrl,
      );
      // Clear cache so product details will be refetched
      clearProductDetailsCache(productId);
      return variant;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<ProductVariant?> updateVariant({
    required int productId,
    required int variantId,
    required String name,
    String? sku,
    double? price,
    double priceAdjustment = 0,
    int stock = 0,
    bool isActive = true,
    List<int>? attributeValueIds,
    String? imageUrl,
  }) async {
    try {
      final variant = await _productRepository.updateVariant(
        productId: productId,
        variantId: variantId,
        name: name,
        sku: sku,
        price: price,
        priceAdjustment: priceAdjustment,
        stock: stock,
        isActive: isActive,
        attributeValueIds: attributeValueIds,
        imageUrl: imageUrl,
      );
      // Clear cache so product details will be refetched
      clearProductDetailsCache(productId);
      return variant;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<ProductVariant?> updateVariantStock({
    required int productId,
    required int variantId,
    required int quantity,
  }) async {
    try {
      final variant = await _productRepository.updateVariantStock(
        productId: productId,
        variantId: variantId,
        quantity: quantity,
      );
      // Clear cache so product details will be refetched
      clearProductDetailsCache(productId);
      await loadLowStockProducts();
      return variant;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteVariant({
    required int productId,
    required int variantId,
  }) async {
    try {
      await _productRepository.deleteVariant(
        productId: productId,
        variantId: variantId,
      );
      // Clear cache so product details will be refetched
      clearProductDetailsCache(productId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
