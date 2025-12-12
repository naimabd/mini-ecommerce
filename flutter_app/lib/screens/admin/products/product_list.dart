import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../providers/product_provider.dart';
import '../../../models/product.dart';
import '../../../models/category.dart' as models;
import '../../../models/brand.dart';
import './product_card.dart';
import '../../../widgets/network_image_or_svg.dart';

class ProductList extends StatefulWidget {
  final void Function(Product) onEdit;

  const ProductList({super.key, required this.onEdit});

  @override
  State<ProductList> createState() => _ProductListState();
}

enum _StockFilter { all, inStock, lowStock, outOfStock }

class _ProductListState extends State<ProductList> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;
  int? _selectedCategoryId;
  int? _selectedBrandId;
  _StockFilter _stockFilter = _StockFilter.all;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Load admin products on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadAdminProducts(refresh: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<ProductProvider>().loadMoreAdminProducts();
    }
  }

  bool get _hasActiveFilters =>
      _selectedCategoryId != null ||
      _selectedBrandId != null ||
      _stockFilter != _StockFilter.all;

  String? get _stockStatusValue {
    switch (_stockFilter) {
      case _StockFilter.all:
        return null;
      case _StockFilter.inStock:
        return 'in_stock';
      case _StockFilter.lowStock:
        return 'low_stock';
      case _StockFilter.outOfStock:
        return 'out_of_stock';
    }
  }

  void _applyFilters() {
    context.read<ProductProvider>().setAdminFilters(
          search: _searchController.text,
          categoryId: _selectedCategoryId,
          brandId: _selectedBrandId,
          stockStatus: _stockStatusValue,
        );
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _applyFilters();
    });
  }

  void _clearAllFilters() {
    setState(() {
      _searchController.clear();
      _selectedCategoryId = null;
      _selectedBrandId = null;
      _stockFilter = _StockFilter.all;
    });
    context.read<ProductProvider>().clearAdminFilters();
  }

  String _getStockFilterLabel(_StockFilter filter) {
    switch (filter) {
      case _StockFilter.all:
        return 'All Stock';
      case _StockFilter.inStock:
        return 'In Stock';
      case _StockFilter.lowStock:
        return 'Low Stock';
      case _StockFilter.outOfStock:
        return 'Out of Stock';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        if (productProvider.isLoadingAdminProducts && productProvider.adminProducts.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final products = productProvider.adminProducts;
        final categories = productProvider.categories;
        final brands = productProvider.brands;
        final hasSearch = _searchController.text.isNotEmpty;

        return Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n.searchProducts,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: hasSearch
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _applyFilters();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                ),
                onChanged: _onSearchChanged,
              ),
            ),
            // Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  // Category Filter
                  FilterChipDropdown<int?>(
                    label: _selectedCategoryId == null
                        ? l10n.categories
                        : categories
                              .where((c) => c.id == _selectedCategoryId)
                              .firstOrNull
                              ?.name ??
                            l10n.categories,
                    isSelected: _selectedCategoryId != null,
                    onTap: () => _showCategoryFilter(context, categories),
                  ),
                  const SizedBox(width: 8),
                  // Brand Filter
                  FilterChipDropdown<int?>(
                    label: _selectedBrandId == null
                        ? l10n.brands
                        : brands
                              .where((b) => b.id == _selectedBrandId)
                              .firstOrNull
                              ?.name ??
                            l10n.brands,
                    isSelected: _selectedBrandId != null,
                    onTap: () => _showBrandFilter(context, brands),
                  ),
                  const SizedBox(width: 8),
                  // Stock Filter
                  FilterChipDropdown<_StockFilter>(
                    label: _getStockFilterLabel(_stockFilter),
                    isSelected: _stockFilter != _StockFilter.all,
                    onTap: () => _showStockFilter(context),
                  ),
                  // Clear All Filters
                  if (_hasActiveFilters) ...[
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.clear, size: 16),
                      label: const Text('Clear'),
                      onPressed: _clearAllFilters,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Results count - always show
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${productProvider.adminProductsTotal} ${productProvider.adminProductsTotal == 1 ? 'product' : 'products'}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            ),
            // Product List
            Expanded(
              child: products.isEmpty && !productProvider.isLoadingAdminProducts
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _hasActiveFilters ? Icons.filter_list_off : Icons.inventory_2_outlined,
                            size: 64,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _hasActiveFilters
                                ? (hasSearch
                                    ? 'No products found for "${_searchController.text}"'
                                    : 'No products match the selected filters')
                                : l10n.noProducts,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          if (_hasActiveFilters) ...[
                            const SizedBox(height: 12),
                            TextButton.icon(
                              onPressed: _clearAllFilters,
                              icon: const Icon(Icons.clear_all),
                              label: const Text('Clear all filters'),
                            ),
                          ],
                        ],
                      ),
                    )
                  : RefreshIndicator(
                          onRefresh: () => productProvider.loadAdminProducts(refresh: true),
                          child: ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(16),
                            itemCount: products.length + (productProvider.hasMoreAdminProducts ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == products.length) {
                                // Loading indicator at the bottom
                                return const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Center(child: CircularProgressIndicator()),
                                );
                              }
                              final product = products[index];
                              return ProductCard(
                                product: product,
                                onEdit: () => widget.onEdit(product),
                                onDelete: () => _confirmDelete(context, productProvider, product),
                              );
                            },
                          ),
                        ),
            ),
          ],
        );
      },
    );
  }

  void _confirmDelete(
      BuildContext context, ProductProvider provider, Product product) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete),
        content: Text('Are you sure you want to delete "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.deleteProduct(product.id);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Product deleted')),
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  void _showCategoryFilter(BuildContext context, List<models.Category> categories) {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        expand: false,
        builder: (context, scrollController) => SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text(
                      l10n.categories,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.clear_all,
                        color: _selectedCategoryId == null
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      title: const Text('All Categories'),
                      selected: _selectedCategoryId == null,
                      onTap: () {
                        setState(() => _selectedCategoryId = null);
                        Navigator.pop(context);
                        _applyFilters();
                      },
                    ),
                    ...categories.map((c) => ListTile(
                          leading: c.imageUrl != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.network(
                                    c.imageUrl!,
                                    width: 32,
                                    height: 32,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const Icon(Icons.category_outlined),
                                  ),
                                )
                              : const Icon(Icons.category_outlined),
                          title: Text(c.name),
                          selected: _selectedCategoryId == c.id,
                          onTap: () {
                            setState(() => _selectedCategoryId = c.id);
                            Navigator.pop(context);
                            _applyFilters();
                          },
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBrandFilter(BuildContext context, List<Brand> brands) {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        expand: false,
        builder: (context, scrollController) => SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text(
                      l10n.brands,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.clear_all,
                        color: _selectedBrandId == null
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      title: const Text('All Brands'),
                      selected: _selectedBrandId == null,
                      onTap: () {
                        setState(() => _selectedBrandId = null);
                        Navigator.pop(context);
                        _applyFilters();
                      },
                    ),
                    ...brands.map((b) => ListTile(
                          leading: b.logoUrl != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: NetworkImageOrSvg(
                                      url: b.logoUrl!,
                                      width: 32,
                                      height: 32,
                                      fit: BoxFit.contain,
                                      errorWidget:
                                          const Icon(Icons.branding_watermark_outlined),
                                    ),
                                  ),
                                )
                              : const Icon(Icons.branding_watermark_outlined),
                          title: Text(b.name),
                          selected: _selectedBrandId == b.id,
                          onTap: () {
                            setState(() => _selectedBrandId = b.id);
                            Navigator.pop(context);
                            _applyFilters();
                          },
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStockFilter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(
                    'Stock Status',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ..._StockFilter.values.map((filter) => ListTile(
                  leading: Icon(
                    _getStockFilterIcon(filter),
                    color: _stockFilter == filter
                        ? Theme.of(context).colorScheme.primary
                        : _getStockFilterColor(filter),
                  ),
                  title: Text(_getStockFilterLabel(filter)),
                  selected: _stockFilter == filter,
                  onTap: () {
                    setState(() => _stockFilter = filter);
                    Navigator.pop(context);
                    _applyFilters();
                  },
                )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  IconData _getStockFilterIcon(_StockFilter filter) {
    switch (filter) {
      case _StockFilter.all:
        return Icons.inventory_2_outlined;
      case _StockFilter.inStock:
        return Icons.check_circle_outline;
      case _StockFilter.lowStock:
        return Icons.warning_outlined;
      case _StockFilter.outOfStock:
        return Icons.error_outline;
    }
  }

  Color? _getStockFilterColor(_StockFilter filter) {
    switch (filter) {
      case _StockFilter.all:
        return null;
      case _StockFilter.inStock:
        return Colors.green;
      case _StockFilter.lowStock:
        return Colors.orange;
      case _StockFilter.outOfStock:
        return Colors.red;
    }
  }
}

/// Filter chip with dropdown arrow
class FilterChipDropdown<T> extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const FilterChipDropdown({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          const SizedBox(width: 4),
          Icon(
            Icons.arrow_drop_down,
            size: 18,
            color: isSelected
                ? Theme.of(context).colorScheme.onPrimaryContainer
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
    );
  }
}
