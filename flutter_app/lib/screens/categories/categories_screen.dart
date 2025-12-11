import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../config/theme.dart';
import '../../providers/product_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/product_card.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;
  bool _showFilters = false;

  // Local filter state (before applying)
  late RangeValues _priceRange;
  late bool _inStockOnly;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProductProvider>();
      if (provider.products.isEmpty) {
        provider.loadProducts();
      }
      // Initialize local filter state from provider
      _priceRange = RangeValues(provider.minPrice, provider.maxPrice);
      _inStockOnly = provider.inStockOnly;
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (value.isEmpty) {
        context.read<ProductProvider>().clearSearch();
      } else {
        context.read<ProductProvider>().search(value);
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<ProductProvider>().loadMore();
    }
  }

  String _getSortLabel(SortOption option) {
    switch (option) {
      case SortOption.popular:
        return 'Popular';
      case SortOption.newest:
        return 'Newest';
      case SortOption.priceLowToHigh:
        return 'Price: Low to High';
      case SortOption.priceHighToLow:
        return 'Price: High to Low';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categories),
        actions: [
          IconButton(
            icon: Icon(
              _showFilters ? Icons.filter_list_off : Icons.filter_list,
            ),
            onPressed: () {
              // Initialize local state when opening filters
              if (!_showFilters) {
                final provider = context.read<ProductProvider>();
                setState(() {
                  _priceRange = RangeValues(provider.minPrice, provider.maxPrice);
                  _inStockOnly = provider.inStockOnly;
                });
              }
              setState(() => _showFilters = !_showFilters);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchProducts,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          _debounce?.cancel();
                          context.read<ProductProvider>().clearSearch();
                          setState(() {});
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() {});
                _onSearchChanged(value);
              },
            ),
          ),

          // Categories Chips - from product data
          Consumer<ProductProvider>(
            builder: (context, provider, _) {
              final categories = provider.productCategories;
              final selectedCategory = provider.selectedCategoryName ?? 'All';

              return SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isSelected = selectedCategory == category ||
                        (selectedCategory == 'All' && category == 'All');
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FilterChip(
                        selected: isSelected,
                        label: Text(category),
                        onSelected: (selected) {
                          provider.setCategory(category);
                        },
                        selectedColor: AppColors.accent.withOpacity(0.2),
                        checkmarkColor: AppColors.accent,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? AppColors.accent
                              : Theme.of(context).colorScheme.onSurface,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),

          // Filters Section
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child:
                _showFilters ? _buildFiltersSection() : const SizedBox.shrink(),
          ),

          // Sort & Count Row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Consumer<ProductProvider>(
                  builder: (context, provider, _) {
                    return Text(
                      l10n.productsCount(provider.products.length),
                      style: Theme.of(context).textTheme.bodyMedium,
                    );
                  },
                ),
                Row(
                  children: [
                    // Brand Filter Dropdown
                    Consumer<ProductProvider>(
                      builder: (context, provider, _) {
                        final brands = provider.productBrands;
                        final selectedBrand = provider.selectedBrandName ?? 'All';

                        return PopupMenuButton<String>(
                          initialValue: selectedBrand,
                          onSelected: (value) {
                            provider.setBrand(value);
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.business_rounded, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                selectedBrand,
                                style:
                                    Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                              ),
                              const Icon(Icons.arrow_drop_down_rounded),
                            ],
                          ),
                          itemBuilder: (context) => brands
                              .map((brand) => PopupMenuItem(
                                    value: brand,
                                    child: Text(brand),
                                  ))
                              .toList(),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    // Sort Dropdown
                    Consumer<ProductProvider>(
                      builder: (context, provider, _) {
                        return PopupMenuButton<SortOption>(
                          initialValue: provider.sortOption,
                          onSelected: (value) {
                            provider.setSortOption(value);
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.sort_rounded, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                _getSortLabel(provider.sortOption),
                                style:
                                    Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                              ),
                              const Icon(Icons.arrow_drop_down_rounded),
                            ],
                          ),
                          itemBuilder: (context) => SortOption.values
                              .map((option) => PopupMenuItem(
                                    value: option,
                                    child: Text(_getSortLabel(option)),
                                  ))
                              .toList(),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Product Grid
          Expanded(
            child: Consumer2<ProductProvider, WishlistProvider>(
              builder: (context, productProvider, wishlistProvider, child) {
                if (productProvider.isLoading &&
                    productProvider.products.isEmpty) {
                  return _buildLoadingGrid();
                }

                if (productProvider.error != null &&
                    productProvider.products.isEmpty) {
                  return _buildErrorView(productProvider.error!);
                }

                final products = productProvider.products;

                if (products.isEmpty) {
                  return _buildEmptyView();
                }

                return RefreshIndicator(
                  onRefresh: () => productProvider.loadProducts(refresh: true),
                  child: GridView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.68,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: products.length +
                        (productProvider.isLoadingMore ? 2 : 0),
                    itemBuilder: (context, index) {
                      if (index >= products.length) {
                        return _buildLoadingCard();
                      }
                      final product = products[index];
                      return ProductCard(
                        product: product,
                        isFavorite: wishlistProvider.isInWishlist(product.id),
                        onTap: () => context.go('/product/${product.id}'),
                        onFavorite: () => wishlistProvider.toggleWishlist(product),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection() {
    final l10n = AppLocalizations.of(context)!;

    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        final maxPrice = provider.maxProductPrice;

        return Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: Theme.of(context).dividerColor.withOpacity(0.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Price Range Row
              Row(
                children: [
                  Text(
                    l10n.priceRange,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '\$${_priceRange.start.toStringAsFixed(0)} - \$${_priceRange.end.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Slider
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                ),
                child: RangeSlider(
                  values: _priceRange,
                  min: 0,
                  max: maxPrice > 0 ? maxPrice : 1000,
                  divisions: 20,
                  onChanged: (values) {
                    setState(() => _priceRange = values);
                  },
                  activeColor: AppColors.accent,
                ),
              ),
              const SizedBox(height: 8),
              // In Stock Row
              Row(
                children: [
                  Text(
                    l10n.inStockOnly,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const Spacer(),
                  SizedBox(
                    height: 32,
                    child: Transform.scale(
                      scale: 0.9,
                      child: Switch(
                        value: _inStockOnly,
                        onChanged: (value) {
                          setState(() => _inStockOnly = value);
                        },
                        activeColor: AppColors.accent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Action Buttons Row
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                      ),
                      onPressed: () {
                        setState(() {
                          _priceRange = RangeValues(0, maxPrice);
                          _inStockOnly = false;
                        });
                      },
                      child: Text(l10n.reset),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 40),
                      ),
                      onPressed: () {
                        provider.setPriceRange(_priceRange.start, _priceRange.end);
                        provider.setInStockOnly(_inStockOnly);
                        setState(() => _showFilters = false);
                      },
                      child: Text(l10n.apply),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.68,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => _buildLoadingCard(),
    );
  }

  Widget _buildLoadingCard() {
    return Shimmer.fromColors(
      baseColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      highlightColor: Theme.of(context).colorScheme.surface,
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                        height: 16, width: double.infinity, color: Colors.white),
                    const SizedBox(height: 8),
                    Container(height: 14, width: 80, color: Colors.white),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(String error) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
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
              error,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () =>
                  context.read<ProductProvider>().loadProducts(refresh: true),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView() {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noProductsFound,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.tryAdjustingFilters,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color:
                        Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                  ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                context.read<ProductProvider>().clearFilters();
                _searchController.clear();
              },
              child: Text(l10n.clearFilters),
            ),
          ],
        ),
      ),
    );
  }
}
