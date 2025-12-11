import 'package:flutter/material.dart';
import '../models/attribute_type.dart';
import '../models/attribute_value.dart';

class AttributeSelector extends StatelessWidget {
  final AttributeType attributeType;
  final int? selectedValueId;
  final Set<int> availableValueIds;
  final ValueChanged<AttributeValue> onSelected;

  const AttributeSelector({
    super.key,
    required this.attributeType,
    required this.selectedValueId,
    required this.availableValueIds,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isColorType = attributeType.name.toLowerCase() == 'color';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Attribute type label
        Row(
          children: [
            Text(
              attributeType.displayName,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (selectedValueId != null) ...[
              const SizedBox(width: 8),
              Text(
                _getSelectedValueName(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        // Values
        Wrap(
          spacing: isColorType ? 12 : 8,
          runSpacing: isColorType ? 12 : 8,
          children: attributeType.values.map((value) {
            final isSelected = selectedValueId == value.id;
            final isAvailable = availableValueIds.contains(value.id);

            if (isColorType && value.isColorAttribute) {
              return _ColorSwatch(
                value: value,
                isSelected: isSelected,
                isAvailable: isAvailable,
                onTap: () => onSelected(value),
              );
            }

            return _AttributeChip(
              value: value,
              isSelected: isSelected,
              isAvailable: isAvailable,
              onTap: () => onSelected(value),
            );
          }).toList(),
        ),
      ],
    );
  }

  String _getSelectedValueName() {
    try {
      return attributeType.values
          .firstWhere((v) => v.id == selectedValueId)
          .displayValue;
    } catch (_) {
      return '';
    }
  }
}

class _ColorSwatch extends StatelessWidget {
  final AttributeValue value;
  final bool isSelected;
  final bool isAvailable;
  final VoidCallback onTap;

  const _ColorSwatch({
    required this.value,
    required this.isSelected,
    required this.isAvailable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = value.color ?? Colors.grey;
    final isLightColor = _isLightColor(color);

    return Tooltip(
      message: value.displayValue,
      child: GestureDetector(
        onTap: isAvailable ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: Border.all(
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : (isLightColor ? Colors.grey.shade300 : Colors.transparent),
              width: isSelected ? 3 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Checkmark for selected
              if (isSelected)
                Icon(
                  Icons.check,
                  size: 20,
                  color: isLightColor ? Colors.black : Colors.white,
                ),
              // Strikethrough for unavailable
              if (!isAvailable)
                Container(
                  width: 36,
                  height: 2,
                  transform: Matrix4.rotationZ(0.785398), // 45 degrees
                  decoration: BoxDecoration(
                    color: Colors.red.shade400,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isLightColor(Color color) {
    return color.computeLuminance() > 0.5;
  }
}

class _AttributeChip extends StatelessWidget {
  final AttributeValue value;
  final bool isSelected;
  final bool isAvailable;
  final VoidCallback onTap;

  const _AttributeChip({
    required this.value,
    required this.isSelected,
    required this.isAvailable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: isAvailable ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary
              : (isAvailable
                  ? theme.colorScheme.surface
                  : theme.colorScheme.surfaceContainerHighest.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : (isAvailable
                    ? theme.colorScheme.outline.withOpacity(0.3)
                    : theme.colorScheme.outline.withOpacity(0.1)),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          value.displayValue,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isSelected
                ? theme.colorScheme.onPrimary
                : (isAvailable
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurface.withOpacity(0.4)),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            decoration: isAvailable ? null : TextDecoration.lineThrough,
          ),
        ),
      ),
    );
  }
}
