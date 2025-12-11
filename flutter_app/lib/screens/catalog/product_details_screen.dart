import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../config/theme.dart';
import '../../models/product.dart';
import '../../models/product_variant.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/attribute_selector.dart';

class ProductDetailsScreen extends StatefulWidget {
  final int productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;
  bool _showFullDescription = false;
  bool _isInitialized = false;
  int _currentImageIndex = 0;
  final PageController _imagePageController = PageController();

  // Variant selection state
  Map<int, int> _selectedAttributeValues = {}; // attributeTypeId -> attributeValueId
  ProductVariant? _selectedVariant;

  @override
  void initState() {
    super.initState();
    // Fetch product details on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().fetchProductDetails(widget.productId);
    });
  }

  @override
  void dispose() {
    _imagePageController.dispose();
    super.dispose();
  }

  /// Get all images to display (product image + variant images)
  List<String> _getAllImages(Product product) {
    final List<String> images = [];

    // If a variant is selected, show variant images first
    if (_selectedVariant != null && _selectedVariant!.images.isNotEmpty) {
      // Add variant images
      for (final img in _selectedVariant!.images) {
        if (img.imageUrl.isNotEmpty) {
          images.add(img.imageUrl);
        }
      }
    } else if (_selectedVariant != null && _selectedVariant!.primaryImageUrl != null) {
      // If variant has only primary image
      images.add(_selectedVariant!.primaryImageUrl!);
    }

    // Add product main image if not already added
    if (product.imageUrl != null && product.imageUrl!.isNotEmpty) {
      if (!images.contains(product.imageUrl)) {
        images.add(product.imageUrl!);
      }
    }

    // If no variant selected, add all variant images
    if (_selectedVariant == null) {
      for (final variant in product.variants) {
        if (variant.images.isNotEmpty) {
          for (final img in variant.images) {
            if (img.imageUrl.isNotEmpty && !images.contains(img.imageUrl)) {
              images.add(img.imageUrl);
            }
          }
        } else if (variant.primaryImageUrl != null && !images.contains(variant.primaryImageUrl)) {
          images.add(variant.primaryImageUrl!);
        }
      }
    }

    return images;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final productProvider = context.watch<ProductProvider>();
    final cartProvider = context.watch<CartProvider>();
    final wishlistProvider = context.watch<WishlistProvider>();

    final product = productProvider.getProductById(widget.productId);

    // Show loading while fetching product details
    if (product == null && productProvider.isLoadingProductDetail) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.productNotFound,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.go('/'),
                child: Text(l10n.goBack),
              ),
            ],
          ),
        ),
      );
    }

    // Update selected variant when attributes change
    _updateSelectedVariant(product);

    // Calculate cart and stock info
    final effectivePrice = _selectedVariant?.effectivePrice ?? product.price;
    final effectiveStock = _selectedVariant?.stock ?? product.totalStock;
    final effectiveImageUrl = _selectedVariant?.primaryImageUrl ?? product.imageUrl;

    final inCartQty = product.hasVariants && _selectedVariant != null
        ? cartProvider.getQuantityInCart(product.id, variantId: _selectedVariant!.id)
        : cartProvider.getQuantityInCart(product.id);
    final maxQuantity = effectiveStock - inCartQty;
    final isOutOfStock = effectiveStock == 0;
    final canAdd = !isOutOfStock && maxQuantity > 0 && (!product.hasVariants || _selectedVariant != null);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          SliverAppBar(
            expandedHeight: MediaQuery.of(context).size.width,
            pinned: true,
            leading: IconButton(
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/');
                }
              },
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface.withAlpha(230),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            actions: [
              Builder(
                builder: (context) {
                  final isFavorite = wishlistProvider.isInWishlist(product.id);
                  return IconButton(
                    onPressed: () {
                      wishlistProvider.toggleWishlist(product);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isFavorite
                                ? l10n.removedFromWishlist
                                : l10n.addedToWishlist,
                          ),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface.withAlpha(230),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFavorite ? AppColors.accent : null,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                onPressed: () {
                  // TODO: Share functionality
                },
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface.withAlpha(230),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.share_rounded),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _buildImageGallery(context, product),
            ),
          ),

          // Product Details
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.xl),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stock Badge
                    _buildStockBadge(effectiveStock, isOutOfStock),
                    const SizedBox(height: 12),

                    // Product Name
                    Text(
                      product.name,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    const SizedBox(height: 8),

                    // Rating
                    Row(
                      children: [
                        RatingBarIndicator(
                          rating: product.averageRating,
                          itemBuilder: (context, _) => const Icon(
                            Icons.star_rounded,
                            color: AppColors.warning,
                          ),
                          itemCount: 5,
                          itemSize: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          product.averageRating.toStringAsFixed(1),
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${l10n.reviews(product.reviewCount)})',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withAlpha(153),
                                  ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Price
                    _buildPriceSection(context, product, effectivePrice),

                    // Variant Selection
                    if (product.hasVariants) ...[
                      const Divider(height: 32),
                      _buildVariantSelection(context, product),
                    ],

                    const Divider(height: 32),

                    // Description
                    Text(
                      l10n.description,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.description ?? l10n.noDescription,
                      maxLines: _showFullDescription ? null : 3,
                      overflow: _showFullDescription
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withAlpha(179),
                            height: 1.5,
                          ),
                    ),
                    if (product.description != null &&
                        product.description!.length > 100)
                      TextButton(
                        onPressed: () => setState(
                            () => _showFullDescription = !_showFullDescription),
                        child: Text(
                          _showFullDescription ? l10n.showLess : l10n.readMore,
                        ),
                      ),

                    const SizedBox(height: 120), // Space for bottom bar
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(13),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: inCartQty > 0
              ? _buildCartQuantityControls(context, product, cartProvider, inCartQty, effectivePrice, effectiveStock)
              : _buildAddToCartButton(context, product, cartProvider, canAdd, effectivePrice, effectiveStock),
        ),
      ),
    );
  }

  void _updateSelectedVariant(Product product) {
    if (!product.hasVariants) {
      _selectedVariant = null;
      return;
    }

    // Initialize selections if empty
    if (_selectedAttributeValues.isEmpty && product.attributeTypes.isNotEmpty) {
      for (final attrType in product.attributeTypes) {
        // Pre-select first available value for each attribute type
        final availableValues = attrType.values.where((v) {
          // Check if this value is available in any in-stock variant
          return product.variants.any((variant) =>
              variant.isActive &&
              variant.stock > 0 &&
              variant.attributes.any((a) => a.id == v.id));
        }).toList();

        if (availableValues.isNotEmpty) {
          _selectedAttributeValues[attrType.id] = availableValues.first.id;
        }
      }
    }

    // Find variant matching all selected attributes
    if (_selectedAttributeValues.length == product.attributeTypes.length) {
      final selectedValueIds = _selectedAttributeValues.values.toSet();
      _selectedVariant = product.variants.where((variant) {
        final variantValueIds = variant.attributes.map((a) => a.id).toSet();
        return variantValueIds.containsAll(selectedValueIds) &&
            selectedValueIds.containsAll(variantValueIds);
      }).firstOrNull;
    } else {
      _selectedVariant = null;
    }
  }

  Widget _buildPriceSection(BuildContext context, Product product, double effectivePrice) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '\$${effectivePrice.toStringAsFixed(2)}',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppColors.accent,
                fontWeight: FontWeight.bold,
              ),
        ),
        if (product.isOnSale && product.compareAtPrice != null) ...[
          const SizedBox(width: 8),
          Text(
            '\$${product.compareAtPrice!.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withAlpha(102),
                  decoration: TextDecoration.lineThrough,
                ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: AppColors.success.withAlpha(26),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              '-${product.discountPercentage.toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildVariantSelection(BuildContext context, Product product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < product.attributeTypes.length; i++) ...[
          if (i > 0) const SizedBox(height: 20),
          AttributeSelector(
            attributeType: product.attributeTypes[i],
            selectedValueId: _selectedAttributeValues[product.attributeTypes[i].id],
            availableValueIds: _getAvailableValueIds(product, product.attributeTypes[i].id),
            onSelected: (value) {
              setState(() {
                _selectedAttributeValues[product.attributeTypes[i].id] = value.id;
                _quantity = 1; // Reset quantity when changing variant
                _currentImageIndex = 0; // Reset image gallery
                if (_imagePageController.hasClients) {
                  _imagePageController.jumpToPage(0);
                }
              });
            },
          ),
        ],
        // Show selected variant info
        if (_selectedVariant != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withAlpha(51),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  _selectedVariant!.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ] else if (product.hasVariants) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.warning.withAlpha(26),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 8),
                Text(
                  'Please select all options',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Set<int> _getAvailableValueIds(Product product, int attributeTypeId) {
    final Set<int> availableIds = {};

    // Get currently selected values for OTHER attribute types
    final otherSelections = Map<int, int>.from(_selectedAttributeValues);
    otherSelections.remove(attributeTypeId);

    for (final variant in product.variants) {
      if (!variant.isActive || variant.stock == 0) continue;

      // Check if variant matches all other selected attributes
      bool matchesOthers = true;
      for (final entry in otherSelections.entries) {
        final hasMatch = variant.attributes.any((a) =>
            a.attributeTypeId == entry.key && a.id == entry.value);
        if (!hasMatch) {
          matchesOthers = false;
          break;
        }
      }

      if (matchesOthers) {
        // Add values for this attribute type
        for (final attr in variant.attributes) {
          if (attr.attributeTypeId == attributeTypeId) {
            availableIds.add(attr.id);
          }
        }
      }
    }

    return availableIds;
  }

  Widget _buildImageGallery(BuildContext context, Product product) {
    final images = _getAllImages(product);

    // If no images, show placeholder
    if (images.isEmpty) {
      return _buildPlaceholderImage(context);
    }

    // If only one image, show it without carousel
    if (images.length == 1) {
      return _buildProductImage(context, images.first);
    }

    // Reset current index if out of bounds
    if (_currentImageIndex >= images.length) {
      _currentImageIndex = 0;
    }

    return Stack(
      children: [
        // Image PageView
        PageView.builder(
          controller: _imagePageController,
          itemCount: images.length,
          onPageChanged: (index) {
            setState(() {
              _currentImageIndex = index;
            });
          },
          itemBuilder: (context, index) {
            return _buildProductImage(context, images[index]);
          },
        ),

        // Page indicator dots
        Positioned(
          bottom: 16,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(images.length, (index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentImageIndex == index ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentImageIndex == index
                      ? AppColors.accent
                      : Colors.white.withAlpha(153),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ),

        // Image counter
        Positioned(
          bottom: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(128),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '${_currentImageIndex + 1}/${images.length}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),

        // Thumbnail strip at the bottom
        if (images.length > 1)
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 60,
              child: Center(
                child: ListView.builder(
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    final isSelected = _currentImageIndex == index;
                    return GestureDetector(
                      onTap: () {
                        _imagePageController.animateToPage(
                          index,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: Container(
                        width: 50,
                        height: 50,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected ? AppColors.accent : Colors.white.withAlpha(128),
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: CachedNetworkImage(
                            imageUrl: images[index],
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey[300],
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.image, size: 20),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProductImage(BuildContext context, String? imageUrl) {
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: const Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (context, url, error) => _buildPlaceholderImage(context),
      );
    }
    return _buildPlaceholderImage(context);
  }

  Widget _buildPlaceholderImage(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 80,
          color: Theme.of(context).colorScheme.onSurface.withAlpha(51),
        ),
      ),
    );
  }

  Widget _buildStockBadge(int stock, bool isOutOfStock) {
    final l10n = AppLocalizations.of(context)!;
    final isLowStock = stock > 0 && stock < 5;

    Color backgroundColor;
    Color textColor;
    String text;
    IconData icon;

    if (isOutOfStock) {
      backgroundColor = AppColors.error.withAlpha(26);
      textColor = AppColors.error;
      text = l10n.outOfStock;
      icon = Icons.remove_circle_outline_rounded;
    } else if (isLowStock) {
      backgroundColor = AppColors.warning.withAlpha(26);
      textColor = AppColors.warning;
      text = l10n.onlyLeftInStock(stock);
      icon = Icons.warning_amber_rounded;
    } else {
      backgroundColor = AppColors.success.withAlpha(26);
      textColor = AppColors.success;
      text = l10n.inStock;
      icon = Icons.check_circle_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 18),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddToCartButton(
    BuildContext context,
    Product product,
    CartProvider cartProvider,
    bool canAdd,
    double effectivePrice,
    int effectiveStock,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final maxQuantity = effectiveStock;
    const double barHeight = 56.0;

    final isOutOfStock = effectiveStock == 0;
    final needsVariantSelection = product.hasVariants && _selectedVariant == null;

    if (isOutOfStock) {
      return SizedBox(
        height: barHeight,
        child: FilledButton.icon(
          onPressed: null,
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, barHeight),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(Icons.remove_shopping_cart_rounded),
          label: Text(l10n.outOfStock),
        ),
      );
    }

    if (needsVariantSelection) {
      return SizedBox(
        height: barHeight,
        child: FilledButton.icon(
          onPressed: null,
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, barHeight),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(Icons.touch_app_rounded),
          label: const Text('Select Options'),
        ),
      );
    }

    return SizedBox(
      height: barHeight,
      child: Row(
        children: [
          // Quantity Controls
          Container(
            height: barHeight,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildQuantityControlButton(
                  icon: Icons.remove_rounded,
                  onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                  isLeft: true,
                ),
                Container(
                  constraints: const BoxConstraints(minWidth: 40),
                  alignment: Alignment.center,
                  child: Text(
                    '$_quantity',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                _buildQuantityControlButton(
                  icon: Icons.add_rounded,
                  onPressed: _quantity < maxQuantity
                      ? () => setState(() => _quantity++)
                      : null,
                  isRight: true,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Add to Cart Button with Price
          Expanded(
            child: SizedBox(
              height: barHeight,
              child: FilledButton(
                onPressed: canAdd
                    ? () {
                        if (product.hasVariants && _selectedVariant != null) {
                          cartProvider.addVariantToCart(product, _selectedVariant!, quantity: _quantity);
                        } else {
                          cartProvider.addToCart(product, quantity: _quantity);
                        }
                        setState(() => _quantity = 1);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.addedToCart),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      }
                    : null,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, barHeight),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add_shopping_cart_rounded, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '\$${(effectivePrice * _quantity).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityControlButton({
    required IconData icon,
    VoidCallback? onPressed,
    bool isLeft = false,
    bool isRight = false,
    Color? activeColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.horizontal(
          left: isLeft ? const Radius.circular(16) : Radius.zero,
          right: isRight ? const Radius.circular(16) : Radius.zero,
        ),
        child: Container(
          width: 48,
          height: 56,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 22,
            color: onPressed != null
                ? (activeColor ?? Theme.of(context).colorScheme.onSurface)
                : Theme.of(context).colorScheme.onSurface.withAlpha(77),
          ),
        ),
      ),
    );
  }

  Widget _buildCartQuantityControls(
    BuildContext context,
    Product product,
    CartProvider cartProvider,
    int inCartQty,
    double effectivePrice,
    int effectiveStock,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final canIncrease = inCartQty < effectiveStock;
    final itemTotal = effectivePrice * inCartQty;
    const double barHeight = 56.0;

    final int? variantId = _selectedVariant?.id;

    return SizedBox(
      height: barHeight,
      child: Row(
        children: [
          // Quantity Controls with delete/decrease
          Container(
            height: barHeight,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Decrease button (or remove if qty = 1)
                _buildQuantityControlButton(
                  icon: inCartQty == 1
                      ? Icons.delete_outline_rounded
                      : Icons.remove_rounded,
                  onPressed: () {
                    if (inCartQty > 1) {
                      cartProvider.updateQuantity(product.id, inCartQty - 1, variantId: variantId);
                    } else {
                      cartProvider.removeFromCart(product.id, variantId: variantId);
                    }
                  },
                  isLeft: true,
                  activeColor: inCartQty == 1 ? AppColors.error : null,
                ),
                // Quantity
                Container(
                  constraints: const BoxConstraints(minWidth: 40),
                  alignment: Alignment.center,
                  child: Text(
                    '$inCartQty',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                // Increase button
                _buildQuantityControlButton(
                  icon: Icons.add_rounded,
                  onPressed: canIncrease
                      ? () => cartProvider.updateQuantity(product.id, inCartQty + 1, variantId: variantId)
                      : null,
                  isRight: true,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // View Cart Button with Price
          Expanded(
            child: SizedBox(
              height: barHeight,
              child: FilledButton(
                onPressed: () => context.go('/cart'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, barHeight),
                  backgroundColor: AppColors.success,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.shopping_cart_rounded, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '\$${itemTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
