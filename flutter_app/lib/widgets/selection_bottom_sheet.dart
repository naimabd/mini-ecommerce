import 'package:flutter/material.dart';
import '../config/theme.dart';

/// A generic item for selection in the bottom sheet
class SelectionItem<T> {
  final T value;
  final String title;
  final String? subtitle;
  final String? imageUrl;
  final IconData? icon;

  const SelectionItem({
    required this.value,
    required this.title,
    this.subtitle,
    this.imageUrl,
    this.icon,
  });
}

/// A reusable bottom sheet for selecting from a list of items
/// with optional images/icons
class SelectionBottomSheet<T> extends StatelessWidget {
  final String title;
  final List<SelectionItem<T>> items;
  final T? selectedValue;
  final bool allowNull;
  final String? nullOptionTitle;
  final IconData? nullOptionIcon;
  final ValueChanged<T?> onSelected;

  const SelectionBottomSheet({
    super.key,
    required this.title,
    required this.items,
    required this.onSelected,
    this.selectedValue,
    this.allowNull = true,
    this.nullOptionTitle,
    this.nullOptionIcon,
  });

  /// Show the selection bottom sheet and return the selected value
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<SelectionItem<T>> items,
    T? selectedValue,
    bool allowNull = true,
    String? nullOptionTitle,
    IconData? nullOptionIcon,
  }) {
    return showModalBottomSheet<T?>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        expand: false,
        builder: (context, scrollController) => SelectionBottomSheet<T>(
          title: title,
          items: items,
          selectedValue: selectedValue,
          allowNull: allowNull,
          nullOptionTitle: nullOptionTitle,
          nullOptionIcon: nullOptionIcon,
          onSelected: (value) => Navigator.pop(context, value),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  title,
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
          // List
          Expanded(
            child: ListView(
              children: [
                // Null option (if allowed)
                if (allowNull)
                  _SelectionTile<T>(
                    title: nullOptionTitle ?? 'None',
                    icon: nullOptionIcon ?? Icons.block_outlined,
                    isSelected: selectedValue == null,
                    onTap: () => onSelected(null),
                  ),
                // Items
                ...items.map((item) => _SelectionTile<T>(
                      title: item.title,
                      subtitle: item.subtitle,
                      imageUrl: item.imageUrl,
                      icon: item.icon,
                      isSelected: selectedValue == item.value,
                      onTap: () => onSelected(item.value),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectionTile<T> extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? imageUrl;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _SelectionTile({
    required this.title,
    this.subtitle,
    this.imageUrl,
    this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.accent.withOpacity(0.1)
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: _buildLeadingContent(context),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          color: isSelected ? AppColors.accent : null,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          : null,
      trailing: isSelected
          ? Icon(Icons.check_circle_rounded, color: AppColors.accent)
          : null,
      onTap: onTap,
    );
  }

  Widget _buildLeadingContent(BuildContext context) {
    final iconWidget = Icon(
      icon ?? Icons.circle_outlined,
      color: isSelected ? AppColors.accent : Colors.grey,
    );

    if (imageUrl != null) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => iconWidget,
      );
    }
    return iconWidget;
  }
}

/// A tile widget that shows the current selection and opens the bottom sheet
class SelectionTile extends StatelessWidget {
  final String label;
  final String? value;
  final String placeholder;
  final IconData icon;
  final String? imageUrl;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const SelectionTile({
    super.key,
    required this.label,
    this.value,
    required this.placeholder,
    required this.icon,
    this.imageUrl,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.5),
          ),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            // Image or icon
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: hasValue
                      ? AppColors.accent.withOpacity(0.1)
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: _buildIcon(context, hasValue),
              ),
            ),
            const SizedBox(width: 12),
            // Label and value
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value ?? placeholder,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: hasValue
                              ? Theme.of(context).colorScheme.onSurface
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: hasValue ? FontWeight.w500 : FontWeight.normal,
                        ),
                  ),
                ],
              ),
            ),
            // Clear button or Arrow
            if (onClear != null)
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: onClear,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              )
            else
              Icon(
                Icons.arrow_drop_down_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(BuildContext context, bool hasValue) {
    final iconWidget = Icon(
      icon,
      color: hasValue ? AppColors.accent : Colors.grey,
      size: 20,
    );

    if (imageUrl != null) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => iconWidget,
      );
    }
    return iconWidget;
  }
}
