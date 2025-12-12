import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../providers/product_provider.dart';
import '../../../models/banner.dart' as models;
import 'banner_card.dart';

/// Widget displaying the list of banners with refresh and delete functionality
class BannerList extends StatelessWidget {
  final void Function(models.Banner) onEdit;

  const BannerList({super.key, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        final banners = productProvider.banners;

        if (banners.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                const Text('No banners yet'),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => productProvider.loadAllBanners(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: banners.length,
            itemBuilder: (context, index) {
              final banner = banners[index];
              return BannerCard(
                banner: banner,
                onEdit: () => onEdit(banner),
                onDelete: () =>
                    _confirmDelete(context, productProvider, banner),
              );
            },
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, ProductProvider provider,
      models.Banner banner) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete),
        content: Text('Are you sure you want to delete "${banner.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.deleteBanner(banner.id);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Banner deleted')),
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
}
