import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repositories/product_repository.dart';
import 'entity_selection_sheet.dart';

/// Helper class to show entity selection sheets with proper loaders
class EntitySelectors {
  /// Shows a product selection sheet with backend search and pagination
  static Future<SelectableItem?> showProductSelector({
    required BuildContext context,
    String? selectedId,
  }) async {
    final repository = context.read<ProductRepository>();

    return EntitySelectionSheet.show(
      context: context,
      title: 'Select Product',
      selectedId: selectedId,
      placeholderIcon: Icons.shopping_bag_outlined,
      loader: ({String? search, required int page, required int pageSize}) async {
        final response = await repository.getProducts(
          page: page,
          size: pageSize,
          search: search,
        );

        return response.content.map((p) => SelectableItem(
          id: p.id.toString(),
          name: p.name,
          subtitle: '\$${p.price.toStringAsFixed(2)}',
          imageUrl: p.imageUrl,
        )).toList();
      },
    );
  }

  /// Shows a category selection sheet with backend search
  static Future<SelectableItem?> showCategorySelector({
    required BuildContext context,
    String? selectedId,
  }) async {
    final repository = context.read<ProductRepository>();

    return EntitySelectionSheet.show(
      context: context,
      title: 'Select Category',
      selectedId: selectedId,
      placeholderIcon: Icons.category_outlined,
      loader: ({String? search, required int page, required int pageSize}) async {
        final categories = await repository.getCategories(search: search);

        // Simple client-side pagination for categories (usually small list)
        final startIndex = page * pageSize;
        if (startIndex >= categories.length) {
          return [];
        }
        final endIndex = (startIndex + pageSize).clamp(0, categories.length);
        final pageItems = categories.sublist(startIndex, endIndex);

        return pageItems.map((c) => SelectableItem(
          id: c.id.toString(),
          name: c.name,
          subtitle: c.description,
          imageUrl: c.imageUrl,
        )).toList();
      },
    );
  }

  /// Shows a brand selection sheet with backend search
  static Future<SelectableItem?> showBrandSelector({
    required BuildContext context,
    String? selectedId,
  }) async {
    final repository = context.read<ProductRepository>();

    return EntitySelectionSheet.show(
      context: context,
      title: 'Select Brand',
      selectedId: selectedId,
      placeholderIcon: Icons.branding_watermark_outlined,
      loader: ({String? search, required int page, required int pageSize}) async {
        final brands = await repository.getBrands(search: search);

        // Simple client-side pagination for brands (usually small list)
        final startIndex = page * pageSize;
        if (startIndex >= brands.length) {
          return [];
        }
        final endIndex = (startIndex + pageSize).clamp(0, brands.length);
        final pageItems = brands.sublist(startIndex, endIndex);

        return pageItems.map((b) => SelectableItem(
          id: b.id.toString(),
          name: b.name,
          subtitle: null,
          imageUrl: b.logoUrl,
        )).toList();
      },
    );
  }
}
