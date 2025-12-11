import 'package:equatable/equatable.dart';
import 'attribute_type.dart';
import 'product_variant.dart';

class Product extends Equatable {
  final int id;
  final String name;
  final String? description;
  final double price;
  final double? compareAtPrice;
  final double? minPrice;
  final double? maxPrice;
  final int stock;
  final String? imageUrl;
  final String? sku;
  final bool isActive;
  final bool isFeatured;
  final bool isOnSale;
  final double discountPercentage;
  final int? categoryId;
  final String? categoryName;
  final int? brandId;
  final String? brandName;
  final String? brandLogoUrl;
  final double averageRating;
  final int reviewCount;
  final DateTime? createdAt;
  final List<ProductVariant> variants;
  final List<AttributeType> attributeTypes;

  const Product({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.compareAtPrice,
    this.minPrice,
    this.maxPrice,
    required this.stock,
    this.imageUrl,
    this.sku,
    this.isActive = true,
    this.isFeatured = false,
    this.isOnSale = false,
    this.discountPercentage = 0,
    this.categoryId,
    this.categoryName,
    this.brandId,
    this.brandName,
    this.brandLogoUrl,
    this.averageRating = 0,
    this.reviewCount = 0,
    this.createdAt,
    this.variants = const [],
    this.attributeTypes = const [],
  });

  /// Check if this product has variants
  bool get hasVariants => variants.isNotEmpty;

  /// Check if this product has only a single "Default" variant (Shopify-style)
  /// In this case, UI should treat it as a simple product without variants
  bool get hasOnlyDefaultVariant =>
      variants.length == 1 && variants.first.name == 'Default';

  /// Check if this product has real custom variants (not just the default)
  bool get hasCustomVariants => variants.isNotEmpty && !hasOnlyDefaultVariant;

  /// Get total stock (sum of variant stocks if has variants, otherwise product stock)
  int get totalStock {
    if (!hasVariants) return stock;
    return variants
        .where((v) => v.isActive)
        .fold(0, (sum, v) => sum + v.stock);
  }

  bool get isOutOfStock => totalStock == 0;
  bool get isLowStock => totalStock > 0 && totalStock < 5;

  /// Get price range string if variants have different prices
  String get priceRangeString {
    // Use minPrice/maxPrice from API if available (list view)
    final min = minPrice ?? price;
    final max = maxPrice ?? price;

    // If variants are loaded (detail view), calculate from variants
    if (hasVariants) {
      final prices = variants.where((v) => v.isActive).map((v) => v.effectivePrice).toList();
      if (prices.isNotEmpty) {
        final variantMin = prices.reduce((a, b) => a < b ? a : b);
        final variantMax = prices.reduce((a, b) => a > b ? a : b);
        if (variantMin == variantMax) {
          return '\$${variantMin.toStringAsFixed(2)}';
        }
        return '\$${variantMin.toStringAsFixed(2)} - \$${variantMax.toStringAsFixed(2)}';
      }
    }

    // Use API-provided min/max prices
    if (min == max) {
      return '\$${min.toStringAsFixed(2)}';
    }
    return '\$${min.toStringAsFixed(2)} - \$${max.toStringAsFixed(2)}';
  }

  /// Get the starting price (minimum variant price or product price)
  double get startingPrice {
    if (!hasVariants) return price;
    final prices = variants.where((v) => v.isActive).map((v) => v.effectivePrice).toList();
    if (prices.isEmpty) return price;
    return prices.reduce((a, b) => a < b ? a : b);
  }

  /// Get available attribute values for a specific attribute type
  List<int> getAvailableAttributeValueIds(String attributeTypeName) {
    final Set<int> ids = {};
    for (final variant in variants.where((v) => v.isActive && v.stock > 0)) {
      for (final attr in variant.attributes) {
        if (attr.attributeTypeName?.toLowerCase() == attributeTypeName.toLowerCase()) {
          ids.add(attr.id);
        }
      }
    }
    return ids.toList();
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      compareAtPrice: json['compareAtPrice'] != null
          ? (json['compareAtPrice'] as num).toDouble()
          : null,
      minPrice: json['minPrice'] != null
          ? (json['minPrice'] as num).toDouble()
          : null,
      maxPrice: json['maxPrice'] != null
          ? (json['maxPrice'] as num).toDouble()
          : null,
      stock: json['stock'] as int? ?? 0,
      imageUrl: json['imageUrl'] as String?,
      sku: json['sku'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      isFeatured: json['isFeatured'] as bool? ?? false,
      isOnSale: json['isOnSale'] as bool? ?? false,
      discountPercentage: json['discountPercentage'] != null
          ? (json['discountPercentage'] as num).toDouble()
          : 0,
      categoryId: json['categoryId'] as int?,
      categoryName: json['categoryName'] as String?,
      brandId: json['brandId'] as int?,
      brandName: json['brandName'] as String?,
      brandLogoUrl: json['brandLogoUrl'] as String?,
      averageRating: json['averageRating'] != null
          ? (json['averageRating'] as num).toDouble()
          : 0,
      reviewCount: json['reviewCount'] as int? ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      variants: json['variants'] != null
          ? (json['variants'] as List)
              .map((v) => ProductVariant.fromJson(v as Map<String, dynamic>))
              .toList()
          : [],
      attributeTypes: json['attributeTypes'] != null
          ? (json['attributeTypes'] as List)
              .map((a) => AttributeType.fromJson(a as Map<String, dynamic>))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'compareAtPrice': compareAtPrice,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'stock': stock,
      'imageUrl': imageUrl,
      'sku': sku,
      'isActive': isActive,
      'isFeatured': isFeatured,
      'isOnSale': isOnSale,
      'discountPercentage': discountPercentage,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'brandId': brandId,
      'brandName': brandName,
      'brandLogoUrl': brandLogoUrl,
      'averageRating': averageRating,
      'reviewCount': reviewCount,
      'createdAt': createdAt?.toIso8601String(),
      'variants': variants.map((v) => v.toJson()).toList(),
      'attributeTypes': attributeTypes.map((a) => a.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        price,
        compareAtPrice,
        minPrice,
        maxPrice,
        stock,
        imageUrl,
        sku,
        isActive,
        isFeatured,
        isOnSale,
        discountPercentage,
        categoryId,
        categoryName,
        brandId,
        brandName,
        brandLogoUrl,
        averageRating,
        reviewCount,
        createdAt,
        variants,
        attributeTypes,
      ];
}
