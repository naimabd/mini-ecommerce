import 'package:equatable/equatable.dart';
import 'attribute_value.dart';

class ProductVariant extends Equatable {
  final int id;
  final int productId;
  final String sku;
  final String name;
  final double? price;
  final double priceAdjustment;
  final double effectivePrice;
  final int stock;
  final bool isActive;
  final String? primaryImageUrl;
  final List<AttributeValue> attributes;
  final List<VariantImage> images;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProductVariant({
    required this.id,
    required this.productId,
    required this.sku,
    required this.name,
    this.price,
    this.priceAdjustment = 0,
    required this.effectivePrice,
    required this.stock,
    this.isActive = true,
    this.primaryImageUrl,
    this.attributes = const [],
    this.images = const [],
    this.createdAt,
    this.updatedAt,
  });

  bool get isOutOfStock => stock == 0;
  bool get isLowStock => stock > 0 && stock < 5;

  /// Get attribute value for a specific attribute type
  AttributeValue? getAttributeByType(String typeName) {
    try {
      return attributes.firstWhere(
        (attr) => attr.attributeTypeName?.toLowerCase() == typeName.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Get formatted attribute string (e.g., "Black / 256 GB")
  String get attributeString {
    return attributes.map((a) => a.displayValue).join(' / ');
  }

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: json['id'] as int,
      productId: json['productId'] as int,
      sku: json['sku'] as String,
      name: json['name'] as String,
      price: json['price'] != null ? (json['price'] as num).toDouble() : null,
      priceAdjustment: json['priceAdjustment'] != null
          ? (json['priceAdjustment'] as num).toDouble()
          : 0,
      effectivePrice: (json['effectivePrice'] as num).toDouble(),
      stock: json['stock'] as int,
      isActive: json['isActive'] as bool? ?? true,
      primaryImageUrl: json['primaryImageUrl'] as String?,
      attributes: json['attributes'] != null
          ? (json['attributes'] as List)
              .map((a) => AttributeValue.fromJson(a as Map<String, dynamic>))
              .toList()
          : [],
      images: json['images'] != null
          ? (json['images'] as List)
              .map((i) => VariantImage.fromJson(i as Map<String, dynamic>))
              .toList()
          : [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'sku': sku,
      'name': name,
      'price': price,
      'priceAdjustment': priceAdjustment,
      'effectivePrice': effectivePrice,
      'stock': stock,
      'isActive': isActive,
      'primaryImageUrl': primaryImageUrl,
      'attributes': attributes.map((a) => a.toJson()).toList(),
      'images': images.map((i) => i.toJson()).toList(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        productId,
        sku,
        name,
        price,
        priceAdjustment,
        effectivePrice,
        stock,
        isActive,
        primaryImageUrl,
        attributes,
        images,
        createdAt,
        updatedAt,
      ];
}

class VariantImage extends Equatable {
  final int id;
  final int variantId;
  final String imageUrl;
  final String? altText;
  final int sortOrder;
  final bool isPrimary;

  const VariantImage({
    required this.id,
    required this.variantId,
    required this.imageUrl,
    this.altText,
    this.sortOrder = 0,
    this.isPrimary = false,
  });

  factory VariantImage.fromJson(Map<String, dynamic> json) {
    return VariantImage(
      id: json['id'] as int,
      variantId: json['variantId'] as int,
      imageUrl: json['imageUrl'] as String,
      altText: json['altText'] as String?,
      sortOrder: json['sortOrder'] as int? ?? 0,
      isPrimary: json['isPrimary'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'variantId': variantId,
      'imageUrl': imageUrl,
      'altText': altText,
      'sortOrder': sortOrder,
      'isPrimary': isPrimary,
    };
  }

  @override
  List<Object?> get props => [id, variantId, imageUrl, altText, sortOrder, isPrimary];
}
