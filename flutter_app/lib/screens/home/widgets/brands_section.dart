import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../providers/product_provider.dart';
import '../../../widgets/network_image_or_svg.dart';

/// Brands horizontal scroll section for the home screen
class BrandsSection extends StatelessWidget {
  const BrandsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Consumer<ProductProvider>(
      builder: (context, provider, child) {
        final brands = provider.brands;

        if (brands.isEmpty) {
          return const SizedBox.shrink();
        }

        // Split brands into 2 rows
        final midPoint = (brands.length / 2).ceil();
        final row1 = brands.take(midPoint).toList();
        final row2 = brands.skip(midPoint).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Text(
                l10n.brands,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            SizedBox(
              height: 220,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row 1
                    Row(
                      children: row1.map((brand) => _BrandItem(brand: brand)).toList(),
                    ),
                    const SizedBox(height: 12),
                    // Row 2
                    Row(
                      children: row2.map((brand) => _BrandItem(brand: brand)).toList(),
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
}

class _BrandItem extends StatelessWidget {
  final dynamic brand;

  const _BrandItem({required this.brand});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<ProductProvider>().setBrand(brand.name);
        context.go('/categories');
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Circular brand image
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.surface,
                border: Border.all(
                  color: Theme.of(context)
                      .dividerColor
                      .withValues(alpha: 0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipOval(
                child: brand.logoUrl != null
                    ? AspectRatio(
                        aspectRatio: 1,
                        child: NetworkImageOrSvg(
                          url: brand.logoUrl!,
                          fit: BoxFit.contain,
                          width: 70,
                          height: 70,
                          errorWidget: Icon(
                            Icons.business_rounded,
                            color: AppColors.accent,
                            size: 32,
                          ),
                        ),
                      )
                    : Icon(
                        Icons.business_rounded,
                        color: AppColors.accent,
                        size: 32,
                      ),
              ),
            ),
            const SizedBox(height: 8),
            // Brand name
            SizedBox(
              width: 80,
              child: Text(
                brand.name ?? '',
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
