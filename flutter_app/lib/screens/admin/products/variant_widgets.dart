import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../models/product_variant.dart';
import '../../../models/attribute_type.dart';
import '../../../models/attribute_value.dart';
import '../../../providers/product_provider.dart';
import '../../../providers/attribute_provider.dart';
import '../../../repositories/upload_repository.dart';
import '../../../config/theme.dart';

/// Widget to display a variant in a list
class VariantListTile extends StatelessWidget {
  final ProductVariant variant;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const VariantListTile({
    super.key,
    required this.variant,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: variant.isActive
              ? AppColors.accent.withOpacity(0.1)
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Icon(
          Icons.style_outlined,
          color: variant.isActive ? AppColors.accent : Colors.grey,
        ),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              variant.name,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          if (!variant.isActive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Inactive',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
        ],
      ),
      subtitle: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '\$${(variant.price ?? 0).toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.accent,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: variant.stock <= 0
                  ? Colors.red.shade100
                  : variant.stock <= 5
                      ? Colors.orange.shade100
                      : Colors.green.shade100,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              variant.stock <= 0 ? 'Out of Stock' : 'Stock: ${variant.stock}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: variant.stock <= 0
                    ? Colors.red.shade800
                    : variant.stock <= 5
                        ? Colors.orange.shade800
                        : Colors.green.shade800,
              ),
            ),
          ),
          if (variant.sku.isNotEmpty)
            Text(
              variant.sku,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
        ],
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'edit') onEdit();
          if (value == 'delete') onDelete();
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit_outlined, size: 20),
                SizedBox(width: 8),
                Text('Edit'),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outlined,
                    size: 20, color: Theme.of(context).colorScheme.error),
                const SizedBox(width: 8),
                Text('Delete',
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet form for adding/editing variants
class VariantFormSheet extends StatefulWidget {
  final int productId;
  final double basePrice;
  final ProductVariant? variant;
  final VoidCallback onSaved;

  const VariantFormSheet({
    super.key,
    required this.productId,
    required this.basePrice,
    this.variant,
    required this.onSaved,
  });

  @override
  State<VariantFormSheet> createState() => _VariantFormSheetState();
}

class _VariantFormSheetState extends State<VariantFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  bool _isActive = true;
  bool _isLoading = false;

  // Attribute selection: maps typeId to selected valueId
  final Map<int, int> _selectedAttributes = {};

  // Image handling
  File? _selectedImageFile;
  String? _currentImageUrl;
  String? _originalImageUrl;
  bool _imageRemoved = false;
  bool _isUploadingImage = false;

  bool get isEditing => widget.variant != null;

  @override
  void initState() {
    super.initState();
    // Load attribute types
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final attrProvider = context.read<AttributeProvider>();
      attrProvider.loadAttributeTypes().then((_) {
        // Load values for all types
        for (final type in attrProvider.attributeTypes) {
          attrProvider.loadValuesForType(type.id);
        }
      });
    });

    if (widget.variant != null) {
      final v = widget.variant!;
      _nameController.text = v.name;
      _skuController.text = v.sku;
      _priceController.text = (v.price ?? widget.basePrice).toString();
      _stockController.text = v.stock.toString();
      _isActive = v.isActive;
      _currentImageUrl = v.primaryImageUrl;
      _originalImageUrl = v.primaryImageUrl;

      // Pre-select existing attributes
      for (final attr in v.attributes) {
        _selectedAttributes[attr.attributeTypeId] = attr.id;
      }
    } else {
      _priceController.text = widget.basePrice.toString();
      _stockController.text = '0';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImageFile = File(pickedFile.path);
        _imageRemoved = false;
      });
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImageFile = null;
      _currentImageUrl = null;
      _imageRemoved = true;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final productProvider = context.read<ProductProvider>();
    final uploadRepository = context.read<UploadRepository>();
    final name = _nameController.text.trim();
    final sku = _skuController.text.trim().isEmpty ? null : _skuController.text.trim();
    final price = double.tryParse(_priceController.text) ?? widget.basePrice;
    final stock = int.tryParse(_stockController.text) ?? 0;
    final attributeValueIds = _selectedAttributes.values.toList();

    // Handle image upload
    String? imageUrl = _currentImageUrl;
    String? oldImageToDelete;

    if (_selectedImageFile != null) {
      setState(() => _isUploadingImage = true);
      try {
        imageUrl = await uploadRepository.uploadImage(
          _selectedImageFile!,
          UploadType.variant,
        );
        if (_originalImageUrl != null && _originalImageUrl != imageUrl) {
          oldImageToDelete = _originalImageUrl;
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
          _isUploadingImage = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to upload image: $e'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        return;
      }
      setState(() => _isUploadingImage = false);
    } else if (_imageRemoved && _originalImageUrl != null) {
      oldImageToDelete = _originalImageUrl;
      imageUrl = null;
    }

    dynamic result;
    if (isEditing) {
      result = await productProvider.updateVariant(
        productId: widget.productId,
        variantId: widget.variant!.id,
        name: name,
        sku: sku,
        price: price,
        stock: stock,
        isActive: _isActive,
        attributeValueIds: attributeValueIds,
        imageUrl: imageUrl,
      );
    } else {
      result = await productProvider.createVariant(
        productId: widget.productId,
        name: name,
        sku: sku,
        price: price,
        stock: stock,
        isActive: _isActive,
        attributeValueIds: attributeValueIds,
        imageUrl: imageUrl,
      );
    }

    setState(() => _isLoading = false);

    if (result != null) {
      // Delete old image after successful save
      if (oldImageToDelete != null) {
        try {
          await uploadRepository.deleteImage(oldImageToDelete);
        } catch (e) {
          debugPrint('Failed to delete old variant image: $e');
        }
      }
      widget.onSaved();
    } else if (mounted && productProvider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(productProvider.error!),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: 16 + viewInsets.bottom,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Text(
                    isEditing ? 'Edit Variant' : 'Add Variant',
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
              const Divider(),
              const SizedBox(height: 16),
              // Variant Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Variant Name *',
                  hintText: 'e.g., Small, Red, 32GB',
                  prefixIcon: Icon(Icons.style_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter variant name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Price and Stock
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Price *',
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        final price = double.tryParse(value);
                        if (price == null || price <= 0) {
                          return 'Invalid price';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Stock *',
                        prefixIcon: Icon(Icons.inventory_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        final stock = int.tryParse(value);
                        if (stock == null || stock < 0) {
                          return 'Invalid stock';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // SKU
              TextFormField(
                controller: _skuController,
                decoration: const InputDecoration(
                  labelText: 'SKU',
                  prefixIcon: Icon(Icons.qr_code_outlined),
                ),
              ),
              const SizedBox(height: 16),
              // Variant Image
              Text(
                'Variant Image',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: _buildVariantImagePicker(),
              ),
              const SizedBox(height: 16),
              // Attribute Selection
              _buildAttributeSelection(),
              // Active toggle
              SwitchListTile(
                title: const Text('Active'),
                subtitle: const Text('Show this variant to customers'),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
              const SizedBox(height: 24),
              // Submit Button
              FilledButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(isEditing ? 'Update Variant' : 'Add Variant'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVariantImagePicker() {
    final hasImage = _selectedImageFile != null || (_currentImageUrl != null && !_imageRemoved);
    const double size = 120;

    return GestureDetector(
      onTap: _isUploadingImage ? null : _pickImage,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: hasImage
            ? Stack(
                children: [
                  _selectedImageFile != null
                      ? Image.file(
                          _selectedImageFile!,
                          width: size,
                          height: size,
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                          _currentImageUrl!,
                          width: size,
                          height: size,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, e, st) => const Center(
                            child: Icon(Icons.broken_image_outlined),
                          ),
                        ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton.filled(
                      onPressed: _removeImage,
                      icon: const Icon(Icons.close, size: 16),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(4),
                        minimumSize: const Size(24, 24),
                      ),
                    ),
                  ),
                  if (_isUploadingImage)
                    Container(
                      color: Colors.black38,
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 36,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add Image',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildAttributeSelection() {
    return Consumer<AttributeProvider>(
      builder: (context, attrProvider, child) {
        final types = attrProvider.attributeTypes;

        if (types.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Attributes',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            ...types.map((type) => _buildAttributeTypeSelector(type, attrProvider)),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Widget _buildAttributeTypeSelector(AttributeType type, AttributeProvider attrProvider) {
    final values = attrProvider.getValuesForType(type.id);
    final selectedValueId = _selectedAttributes[type.id];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            type.displayName,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 6),
          if (values.isEmpty)
            Text(
              'No values available',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: values.map((value) {
                final isSelected = selectedValueId == value.id;
                return _buildAttributeChip(value, isSelected, type.id);
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildAttributeChip(AttributeValue value, bool isSelected, int typeId) {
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
          if (selected) {
            _selectedAttributes[typeId] = value.id;
          } else {
            _selectedAttributes.remove(typeId);
          }
        });
      },
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
      checkmarkColor: Theme.of(context).colorScheme.primary,
    );
  }
}
