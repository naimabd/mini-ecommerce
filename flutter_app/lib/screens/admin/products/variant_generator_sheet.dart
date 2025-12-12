import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/attribute_provider.dart';
import '../../../models/attribute_type.dart';
import '../../../models/attribute_value.dart';
import 'pending_variant_widgets.dart';

/// Sheet for generating variants from attributes
class VariantGeneratorSheet extends StatefulWidget {
  final double basePrice;
  final String baseSku;
  final int baseStock;
  final int? productId;
  final void Function(List<PendingVariant>) onGenerated;

  const VariantGeneratorSheet({
    super.key,
    required this.basePrice,
    required this.baseSku,
    required this.baseStock,
    this.productId,
    required this.onGenerated,
  });

  @override
  State<VariantGeneratorSheet> createState() => _VariantGeneratorSheetState();
}

class _VariantGeneratorSheetState extends State<VariantGeneratorSheet> {
  // Multi-select: typeId -> Set of selected value IDs
  final Map<int, Set<int>> _selectedAttributeValues = {};
  List<PendingVariant> _generatedVariants = [];
  bool _isGenerating = false;
  bool _showPreview = false;

  // Price and stock for all variants
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  bool _useSamePriceForAll = true;
  bool _useSameStockForAll = true;

  @override
  void initState() {
    super.initState();
    // Initialize price and stock with base values
    _priceController.text = widget.basePrice.toStringAsFixed(2);
    _stockController.text = widget.baseStock.toString();

    // Load attribute types and values
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final attrProvider = context.read<AttributeProvider>();
      attrProvider.loadAttributeTypes().then((_) {
        for (final type in attrProvider.attributeTypes) {
          attrProvider.loadValuesForType(type.id);
        }
      });
    });
  }

  @override
  void dispose() {
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Generate Variants',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        'Select attribute values to generate combinations',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Content
          Expanded(
            child: _showPreview
                ? _buildPreviewList(scrollController)
                : _buildAttributeSelector(scrollController),
          ),
          // Bottom Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
            ),
            child: SafeArea(
              child: _showPreview
                  ? Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() => _showPreview = false),
                            child: const Text('Back'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            onPressed: _isGenerating ? null : _createVariants,
                            icon: _isGenerating
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.check),
                            label: Text('Create ${_generatedVariants.length} Variants'),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${_calculateCombinationCount()} combinations',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Text(
                                'will be generated',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: _calculateCombinationCount() > 0 ? _generatePreview : null,
                          icon: const Icon(Icons.preview),
                          label: const Text('Preview'),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttributeSelector(ScrollController scrollController) {
    return Consumer<AttributeProvider>(
      builder: (context, attrProvider, child) {
        final attributes = attrProvider.attributeTypes;

        if (attributes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.tune_outlined,
                  size: 48,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                const Text('No attributes available'),
                const SizedBox(height: 8),
                const Text(
                  'Create attributes in the Attributes section first',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          );
        }

        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            // Price and Stock section
            _buildPriceStockSection(),
            const SizedBox(height: 16),
            // Attributes header
            Text(
              'Select Attributes',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose attribute values to generate variant combinations',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 12),
            // Attribute sections
            ...attributes.map((attr) => _buildAttributeSection(attr, attrProvider)),
          ],
        );
      },
    );
  }

  Widget _buildPriceStockSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.settings_outlined,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Variant Settings',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Price field
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Price for all variants',
                      prefixIcon: const Icon(Icons.attach_money),
                      suffixIcon: _useSamePriceForAll
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.sync, size: 20),
                              onPressed: () {
                                setState(() => _useSamePriceForAll = true);
                              },
                              tooltip: 'Apply same price to all',
                            ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Stock field
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _stockController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Stock for all variants',
                      prefixIcon: const Icon(Icons.inventory_2_outlined),
                      suffixIcon: _useSameStockForAll
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.sync, size: 20),
                              onPressed: () {
                                setState(() => _useSameStockForAll = true);
                              },
                              tooltip: 'Apply same stock to all',
                            ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'These values will be applied to all generated variants',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttributeSection(AttributeType attr, AttributeProvider attrProvider) {
    final values = attrProvider.getValuesForType(attr.id);
    final selectedValues = _selectedAttributeValues[attr.id] ?? {};
    final allSelected = values.isNotEmpty &&
        selectedValues.length == values.length;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    attr.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      if (allSelected) {
                        _selectedAttributeValues.remove(attr.id);
                      } else {
                        _selectedAttributeValues[attr.id] =
                            values.map((v) => v.id).toSet();
                      }
                    });
                  },
                  child: Text(allSelected ? 'Deselect All' : 'Select All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (values.isEmpty)
              Text(
                'No values defined',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: values.map((value) {
                  final isSelected = selectedValues.contains(value.id);
                  return _buildGeneratorChip(value, isSelected, attr.id);
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGeneratorChip(AttributeValue value, bool isSelected, int typeId) {
    final hasColor = value.isColorAttribute;

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasColor) ...[
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: value.color,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey.shade300,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(value.displayValue),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          final current = _selectedAttributeValues[typeId] ?? <int>{};
          if (selected) {
            current.add(value.id);
          } else {
            current.remove(value.id);
          }
          if (current.isEmpty) {
            _selectedAttributeValues.remove(typeId);
          } else {
            _selectedAttributeValues[typeId] = current;
          }
        });
      },
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
      checkmarkColor: Theme.of(context).colorScheme.primary,
    );
  }

  int _calculateCombinationCount() {
    if (_selectedAttributeValues.isEmpty) return 0;

    int count = 1;
    for (final values in _selectedAttributeValues.values) {
      if (values.isNotEmpty) {
        count *= values.length;
      }
    }
    return count;
  }

  void _generatePreview() {
    final attrProvider = context.read<AttributeProvider>();
    final attributes = attrProvider.attributeTypes;

    // Build list of selected values per attribute type
    final List<List<AttributeSelection>> selectionGroups = [];

    for (final entry in _selectedAttributeValues.entries) {
      final typeId = entry.key;
      final valueIds = entry.value;

      final attrType = attributes.firstWhere(
        (a) => a.id == typeId,
        orElse: () => throw StateError('Attribute not found'),
      );

      final typeValues = attrProvider.getValuesForType(typeId);
      final selections = valueIds.map((valueId) {
        final value = typeValues.firstWhere((v) => v.id == valueId);
        return AttributeSelection(
          typeId: typeId,
          typeName: attrType.name,
          valueId: valueId,
          valueName: value.displayValue,
        );
      }).toList();

      if (selections.isNotEmpty) {
        selectionGroups.add(selections);
      }
    }

    if (selectionGroups.isEmpty) return;

    // Generate cartesian product
    final combinations = _cartesianProduct(selectionGroups);

    // Get price and stock from input fields
    final price = double.tryParse(_priceController.text) ?? widget.basePrice;
    final stock = int.tryParse(_stockController.text) ?? widget.baseStock;

    // Create variant data for each combination
    _generatedVariants = combinations.map((combo) {
      final variantName = combo.map((s) => s.valueName).join(' / ');
      final skuSuffix = combo.map((s) => _generateSkuPart(s.valueName)).join('-');
      final sku = widget.baseSku.isNotEmpty
          ? '${widget.baseSku}-$skuSuffix'
          : skuSuffix;

      return PendingVariant(
        name: variantName,
        sku: sku.toUpperCase(),
        price: price,
        stock: stock,
        isActive: true,
        attributeValueIds: combo.map((s) => s.valueId).toList(),
      );
    }).toList();

    setState(() => _showPreview = true);
  }

  String _generateSkuPart(String value) {
    // Take first 3 characters, remove spaces, uppercase
    final cleaned = value.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    return cleaned.length > 3 ? cleaned.substring(0, 3) : cleaned;
  }

  List<List<AttributeSelection>> _cartesianProduct(
    List<List<AttributeSelection>> lists,
  ) {
    if (lists.isEmpty) return [];
    if (lists.length == 1) return lists.first.map((e) => [e]).toList();

    List<List<AttributeSelection>> result = lists.first.map((e) => [e]).toList();

    for (int i = 1; i < lists.length; i++) {
      final newResult = <List<AttributeSelection>>[];
      for (final existing in result) {
        for (final item in lists[i]) {
          newResult.add([...existing, item]);
        }
      }
      result = newResult;
    }

    return result;
  }

  Widget _buildPreviewList(ScrollController scrollController) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      children: [
        // Apply to all section
        Card(
          color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.sync,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Apply to All Variants',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Price',
                          prefixIcon: Icon(Icons.attach_money, size: 20),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Stock',
                          prefixIcon: Icon(Icons.inventory_2_outlined, size: 20),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.tonal(
                      onPressed: _applyToAll,
                      child: const Text('Apply'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Variants (${_generatedVariants.length})',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tap a variant to edit its price or stock individually',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 12),
        // Variant list
        ...List.generate(_generatedVariants.length, (index) {
          final variant = _generatedVariants[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () => _editVariant(index),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            variant.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'SKU: ${variant.sku ?? ""}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '\$${variant.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        Text(
                          'Stock: ${variant.stock}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  void _applyToAll() {
    final price = double.tryParse(_priceController.text);
    final stock = int.tryParse(_stockController.text);

    if (price == null && stock == null) return;

    setState(() {
      for (int i = 0; i < _generatedVariants.length; i++) {
        final v = _generatedVariants[i];
        _generatedVariants[i] = PendingVariant(
          name: v.name,
          sku: v.sku,
          price: price ?? v.price,
          stock: stock ?? v.stock,
          isActive: v.isActive,
          attributeValueIds: v.attributeValueIds,
        );
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Applied to all variants'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _editVariant(int index) {
    final variant = _generatedVariants[index];
    final priceCtrl = TextEditingController(text: variant.price.toStringAsFixed(2));
    final stockCtrl = TextEditingController(text: variant.stock.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Edit ${variant.name}',
          style: const TextStyle(fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Price',
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: stockCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Stock',
                prefixIcon: Icon(Icons.inventory_2_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final newPrice = double.tryParse(priceCtrl.text) ?? variant.price;
              final newStock = int.tryParse(stockCtrl.text) ?? variant.stock;
              setState(() {
                _generatedVariants[index] = PendingVariant(
                  name: variant.name,
                  sku: variant.sku,
                  price: newPrice,
                  stock: newStock,
                  isActive: variant.isActive,
                  attributeValueIds: variant.attributeValueIds,
                );
              });
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _createVariants() async {
    setState(() => _isGenerating = true);
    widget.onGenerated(_generatedVariants);
  }
}

/// Helper class for attribute selection
class AttributeSelection {
  final int typeId;
  final String typeName;
  final int valueId;
  final String valueName;

  AttributeSelection({
    required this.typeId,
    required this.typeName,
    required this.valueId,
    required this.valueName,
  });
}
