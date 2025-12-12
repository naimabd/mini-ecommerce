import 'package:flutter/material.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../models/banner.dart' as models;

/// Card widget to display a banner in the admin list
class BannerCard extends StatelessWidget {
  final models.Banner banner;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const BannerCard({
    super.key,
    required this.banner,
    required this.onEdit,
    required this.onDelete,
  });

  Color _parseColor(String? hexColor, Color fallback) {
    if (hexColor == null || hexColor.isEmpty) return fallback;
    try {
      String hex = hexColor.replaceAll('#', '');
      if (hex.length == 6) hex = 'FF$hex';
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return fallback;
    }
  }

  IconData _getLinkIcon() {
    switch (banner.linkType) {
      case models.BannerLinkType.product:
        return Icons.shopping_bag_outlined;
      case models.BannerLinkType.category:
        return Icons.category_outlined;
      case models.BannerLinkType.brand:
        return Icons.branding_watermark_outlined;
      case models.BannerLinkType.url:
        return Icons.link;
      default:
        return Icons.block;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bgColor = _parseColor(banner.backgroundColor, Colors.blue);
    final textColor = _parseColor(banner.textColor, Colors.white);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner preview
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: bgColor,
            ),
            child: Stack(
              children: [
                if (banner.imageUrl != null)
                  Positioned.fill(
                    child: Image.network(
                      banner.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox(),
                    ),
                  ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (banner.title != null)
                        Text(
                          banner.title!,
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      if (banner.subtitle != null)
                        Text(
                          banner.subtitle!,
                          style: TextStyle(
                            color: textColor.withAlpha(230),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                // Status badge
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: banner.isActive ? Colors.green : Colors.grey,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      banner.isActive ? 'Active' : 'Inactive',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                Text(
                  'Order: ${banner.sortOrder}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (banner.linkType != models.BannerLinkType.none) ...[
                  const SizedBox(width: 8),
                  Icon(
                    _getLinkIcon(),
                    size: 14,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: onEdit,
                  tooltip: l10n.edit,
                ),
                IconButton(
                  icon: Icon(
                    Icons.delete_outlined,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: onDelete,
                  tooltip: l10n.delete,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
