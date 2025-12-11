import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../providers/product_provider.dart';
import '../../../models/category.dart' as models;

/// Categories horizontal scroll section for the home screen
class CategoriesSection extends StatelessWidget {
  const CategoriesSection({super.key});

  IconData _getCategoryIcon(String categoryName) {
    final name = categoryName.toLowerCase();
    if (name.contains('electron') || name.contains('computer')) return Icons.devices_rounded;
    if (name.contains('audio') || name.contains('headphone')) return Icons.headphones_rounded;
    if (name.contains('fashion') || name.contains('cloth')) return Icons.checkroom_rounded;
    if (name.contains('home') || name.contains('office')) return Icons.home_rounded;
    if (name.contains('beauty') || name.contains('spa')) return Icons.spa_rounded;
    if (name.contains('sport')) return Icons.sports_basketball_rounded;
    if (name.contains('book')) return Icons.menu_book_rounded;
    if (name.contains('light')) return Icons.light_mode_rounded;
    return Icons.category_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Consumer<ProductProvider>(
      builder: (context, provider, child) {
        final categoryNames = provider.productCategories.where((c) => c != 'All').toList();
        final apiCategories = provider.categories;
        final isInitialLoad = categoryNames.isEmpty && provider.isLoading;

        if (categoryNames.isEmpty && !isInitialLoad) {
          return const SizedBox.shrink();
        }

        // Split categories into 2 rows
        final midPoint = (categoryNames.length / 2).ceil();
        final row1 = categoryNames.take(midPoint).toList();
        final row2 = categoryNames.skip(midPoint).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.categories,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextButton(
                    onPressed: () => context.go('/categories'),
                    child: Text(l10n.seeAll),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 220,
              child: isInitialLoad
                  ? _buildLoading(context)
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Row 1
                          Row(
                            children: row1.map((categoryName) {
                              final apiCategory = apiCategories.cast<models.Category?>().firstWhere(
                                (c) => c?.name.toLowerCase() == categoryName.toLowerCase(),
                                orElse: () => null,
                              );
                              final productCount = provider.getProductCountForCategory(categoryName);
                              return _CategoryItem(
                                categoryName: categoryName,
                                imageUrl: apiCategory?.imageUrl,
                                productCount: productCount,
                                icon: _getCategoryIcon(categoryName),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 12),
                          // Row 2
                          Row(
                            children: row2.map((categoryName) {
                              final apiCategory = apiCategories.cast<models.Category?>().firstWhere(
                                (c) => c?.name.toLowerCase() == categoryName.toLowerCase(),
                                orElse: () => null,
                              );
                              final productCount = provider.getProductCountForCategory(categoryName);
                              return _CategoryItem(
                                categoryName: categoryName,
                                imageUrl: apiCategory?.imageUrl,
                                productCount: productCount,
                                icon: _getCategoryIcon(categoryName),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoading(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Shimmer.fromColors(
            baseColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            highlightColor: Theme.of(context).colorScheme.surface,
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 50,
                  height: 12,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final String categoryName;
  final String? imageUrl;
  final int productCount;
  final IconData icon;

  const _CategoryItem({
    required this.categoryName,
    this.imageUrl,
    required this.productCount,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<ProductProvider>().setCategory(categoryName);
        context.go('/categories');
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Circular category image with rounded square shape
            Container(
              width: 65,
              height: 65,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Theme.of(context).colorScheme.surface,
                border: Border.all(
                  color: AppColors.accent.withOpacity(0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: imageUrl != null
                    ? Image.network(
                        imageUrl!,
                        fit: BoxFit.cover,
                        width: 65,
                        height: 65,
                        errorBuilder: (_, __, ___) => Icon(
                          icon,
                          color: AppColors.accent,
                          size: 28,
                        ),
                      )
                    : Icon(
                        icon,
                        color: AppColors.accent,
                        size: 28,
                      ),
              ),
            ),
            const SizedBox(height: 8),
            // Category name
            SizedBox(
              width: 80,
              child: Text(
                categoryName,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
