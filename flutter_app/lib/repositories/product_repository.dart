import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/product.dart';
import '../models/product_variant.dart';
import '../models/category.dart' as models;
import '../models/banner.dart' as models;
import '../models/brand.dart';
import 'api_service.dart';

class PaginatedResponse<T> {
  final List<T> content;
  final int totalPages;
  final int totalElements;
  final int currentPage;
  final bool isLast;

  PaginatedResponse({
    required this.content,
    required this.totalPages,
    required this.totalElements,
    required this.currentPage,
    required this.isLast,
  });
}

class ProductRepository {
  final ApiService _apiService;

  ProductRepository(this._apiService);

  Future<PaginatedResponse<Product>> getProducts({
    int page = 0,
    int size = 20,
    String? search,
    String? filter,
    int? categoryId,
    int? brandId,
    String? stockStatus,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'size': size,
        if (search != null && search.isNotEmpty) 'search': search,
        if (filter != null && filter.isNotEmpty) 'filter': filter,
        if (categoryId != null) 'categoryId': categoryId,
        if (brandId != null) 'brandId': brandId,
        if (stockStatus != null && stockStatus.isNotEmpty) 'stockStatus': stockStatus,
      };

      final response = await _apiService.get(
        ApiConfig.products,
        queryParameters: queryParams,
      );

      final data = response.data;
      final products = (data['content'] as List)
          .map((e) => Product.fromJson(e))
          .toList();

      return PaginatedResponse(
        content: products,
        totalPages: data['totalPages'] ?? 1,
        totalElements: data['totalElements'] ?? products.length,
        currentPage: data['number'] ?? page,
        isLast: data['last'] ?? true,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Product> getProductById(int id) async {
    try {
      final response = await _apiService.get('${ApiConfig.products}/$id');
      return Product.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Product> createProduct({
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
      final response = await _apiService.post(
        ApiConfig.products,
        data: {
          'name': name,
          'description': description,
          'price': price,
          'compareAtPrice': compareAtPrice,
          'stock': stock,
          'imageUrl': imageUrl,
          'sku': sku,
          'categoryId': categoryId,
          'brandId': brandId,
          'isFeatured': isFeatured ?? false,
          'isActive': true,
          'isOnSale': isOnSale ?? false,
          'discountPercentage': discountPercentage ?? 0,
        },
      );
      return Product.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Product> updateProduct({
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
      final response = await _apiService.put(
        '${ApiConfig.products}/$id',
        data: {
          'name': name,
          'description': description,
          'price': price,
          'compareAtPrice': compareAtPrice,
          'stock': stock,
          'imageUrl': imageUrl,
          'sku': sku,
          'categoryId': categoryId,
          'brandId': brandId,
          'isFeatured': isFeatured ?? false,
          'isActive': isActive ?? true,
          'isOnSale': isOnSale ?? false,
          'discountPercentage': discountPercentage ?? 0,
        },
      );
      return Product.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      await _apiService.delete('${ApiConfig.products}/$id');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Product>> getLowStockProducts() async {
    try {
      final response = await _apiService.get(ApiConfig.adminLowStock);
      return (response.data as List)
          .map((e) => Product.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<models.Category>> getCategories({String? search}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final response = await _apiService.get(
        ApiConfig.categories,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
      return (response.data as List)
          .map((e) => models.Category.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<models.Banner>> getBanners() async {
    try {
      final response = await _apiService.get(ApiConfig.banners);
      return (response.data as List)
          .map((e) => models.Banner.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Brand>> getBrands({String? search}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final response = await _apiService.get(
        ApiConfig.brands,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
      return (response.data as List)
          .map((e) => Brand.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Category CRUD
  Future<models.Category> createCategory({
    required String name,
    String? description,
    String? imageUrl,
    int? parentId,
    int sortOrder = 0,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConfig.categories,
        data: {
          'name': name,
          'description': description,
          'imageUrl': imageUrl,
          'parentId': parentId,
          'sortOrder': sortOrder,
          'isActive': true,
        },
      );
      return models.Category.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<models.Category> updateCategory({
    required int id,
    required String name,
    String? description,
    String? imageUrl,
    int? parentId,
    int sortOrder = 0,
    bool isActive = true,
  }) async {
    try {
      final response = await _apiService.put(
        '${ApiConfig.categories}/$id',
        data: {
          'name': name,
          'description': description,
          'imageUrl': imageUrl,
          'parentId': parentId,
          'sortOrder': sortOrder,
          'isActive': isActive,
        },
      );
      return models.Category.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await _apiService.delete('${ApiConfig.categories}/$id');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Brand CRUD
  Future<Brand> createBrand({
    required String name,
    String? logoUrl,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConfig.brands,
        data: {
          'name': name,
          'logoUrl': logoUrl,
          'isActive': true,
        },
      );
      return Brand.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Brand> updateBrand({
    required int id,
    required String name,
    String? logoUrl,
    bool isActive = true,
  }) async {
    try {
      final response = await _apiService.put(
        '${ApiConfig.brands}/$id',
        data: {
          'name': name,
          'logoUrl': logoUrl,
          'isActive': isActive,
        },
      );
      return Brand.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteBrand(int id) async {
    try {
      await _apiService.delete('${ApiConfig.brands}/$id');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============== Variant CRUD ==============

  Future<List<ProductVariant>> getVariants(int productId) async {
    try {
      final response = await _apiService.get(
        '${ApiConfig.products}/$productId/variants',
      );
      return (response.data as List)
          .map((e) => ProductVariant.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductVariant> createVariant({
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
      final data = <String, dynamic>{
        'name': name,
        'sku': sku,
        'price': price,
        'priceAdjustment': priceAdjustment,
        'stock': stock,
        'isActive': isActive,
        'attributeValueIds': attributeValueIds ?? [],
      };

      // Add images if provided
      if (imageUrl != null) {
        data['images'] = [
          {'imageUrl': imageUrl, 'isPrimary': true, 'sortOrder': 0}
        ];
      }

      final response = await _apiService.post(
        '${ApiConfig.products}/$productId/variants',
        data: data,
      );
      return ProductVariant.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductVariant> updateVariant({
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
      final data = <String, dynamic>{
        'name': name,
        'sku': sku,
        'price': price,
        'priceAdjustment': priceAdjustment,
        'stock': stock,
        'isActive': isActive,
        'attributeValueIds': attributeValueIds ?? [],
      };

      // Add images if provided (replaces existing images)
      if (imageUrl != null) {
        data['images'] = [
          {'imageUrl': imageUrl, 'isPrimary': true, 'sortOrder': 0}
        ];
      } else {
        // Clear images if explicitly null
        data['images'] = [];
      }

      final response = await _apiService.put(
        '${ApiConfig.products}/$productId/variants/$variantId',
        data: data,
      );
      return ProductVariant.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductVariant> updateVariantStock({
    required int productId,
    required int variantId,
    required int quantity,
  }) async {
    try {
      final response = await _apiService.patch(
        '${ApiConfig.products}/$productId/variants/$variantId/stock',
        queryParameters: {'quantity': quantity},
      );
      return ProductVariant.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteVariant({
    required int productId,
    required int variantId,
  }) async {
    try {
      await _apiService.delete(
        '${ApiConfig.products}/$productId/variants/$variantId',
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============== Banner CRUD ==============

  Future<List<models.Banner>> getAllBanners() async {
    try {
      final response = await _apiService.get('${ApiConfig.banners}/all');
      return (response.data as List)
          .map((e) => models.Banner.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<models.Banner> createBanner({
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
      final response = await _apiService.post(
        ApiConfig.banners,
        data: {
          'title': title,
          'subtitle': subtitle,
          'imageUrl': imageUrl,
          'backgroundColor': backgroundColor,
          'textColor': textColor,
          'linkType': linkType,
          'linkValue': linkValue,
          'sortOrder': sortOrder,
          'isActive': isActive,
          'startDate': startDate?.toIso8601String(),
          'endDate': endDate?.toIso8601String(),
        },
      );
      return models.Banner.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<models.Banner> updateBanner({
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
      final response = await _apiService.put(
        '${ApiConfig.banners}/$id',
        data: {
          'title': title,
          'subtitle': subtitle,
          'imageUrl': imageUrl,
          'backgroundColor': backgroundColor,
          'textColor': textColor,
          'linkType': linkType,
          'linkValue': linkValue,
          'sortOrder': sortOrder,
          'isActive': isActive,
          'startDate': startDate?.toIso8601String(),
          'endDate': endDate?.toIso8601String(),
        },
      );
      return models.Banner.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteBanner(int id) async {
    try {
      await _apiService.delete('${ApiConfig.banners}/$id');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map && data.containsKey('message')) {
        return data['message'];
      }
    }
    return 'Failed to load products';
  }
}
