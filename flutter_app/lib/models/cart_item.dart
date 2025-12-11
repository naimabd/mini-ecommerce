import 'package:equatable/equatable.dart';
import 'product.dart';
import 'product_variant.dart';

class CartItem extends Equatable {
  final int productId;
  final int? variantId;
  final String productName;
  final String? variantName;
  final double price;
  final int quantity;
  final String? imageUrl;
  final int availableStock;

  const CartItem({
    required this.productId,
    this.variantId,
    required this.productName,
    this.variantName,
    required this.price,
    required this.quantity,
    this.imageUrl,
    required this.availableStock,
  });

  double get itemTotal => price * quantity;

  /// Unique key for cart item (product + variant combination)
  String get cartKey => variantId != null ? '${productId}_$variantId' : '$productId';

  /// Display name including variant info
  String get displayName {
    if (variantName != null && variantName!.isNotEmpty) {
      return '$productName - $variantName';
    }
    return productName;
  }

  /// Create from product without variant (uses totalStock since stock is at variant level)
  factory CartItem.fromProduct(Product product, int quantity) {
    return CartItem(
      productId: product.id,
      variantId: null,
      productName: product.name,
      variantName: null,
      price: product.price,
      quantity: quantity,
      imageUrl: product.imageUrl,
      availableStock: product.totalStock,
    );
  }

  /// Create from product with selected variant
  factory CartItem.fromProductVariant(Product product, ProductVariant variant, int quantity) {
    return CartItem(
      productId: product.id,
      variantId: variant.id,
      productName: product.name,
      variantName: variant.name,
      price: variant.effectivePrice,
      quantity: quantity,
      imageUrl: variant.primaryImageUrl ?? product.imageUrl,
      availableStock: variant.stock,
    );
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['productId'] as int,
      variantId: json['variantId'] as int?,
      productName: json['productName'] as String,
      variantName: json['variantName'] as String?,
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] as int,
      imageUrl: json['imageUrl'] as String?,
      availableStock: json['availableStock'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'variantId': variantId,
      'productName': productName,
      'variantName': variantName,
      'price': price,
      'quantity': quantity,
      'imageUrl': imageUrl,
      'availableStock': availableStock,
    };
  }

  CartItem copyWith({
    int? productId,
    int? variantId,
    String? productName,
    String? variantName,
    double? price,
    int? quantity,
    String? imageUrl,
    int? availableStock,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      variantId: variantId ?? this.variantId,
      productName: productName ?? this.productName,
      variantName: variantName ?? this.variantName,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl ?? this.imageUrl,
      availableStock: availableStock ?? this.availableStock,
    );
  }

  Map<String, dynamic> toOrderItem() {
    return {
      'productId': productId,
      'variantId': variantId,
      'quantity': quantity,
    };
  }

  @override
  List<Object?> get props => [
        productId,
        variantId,
        productName,
        variantName,
        price,
        quantity,
        imageUrl,
        availableStock,
      ];
}
