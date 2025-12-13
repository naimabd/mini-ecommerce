import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers/product_provider.dart';
import '../../models/product.dart';
import '../../models/product_variant.dart';
import '../../widgets/selection_bottom_sheet.dart';
import '../../widgets/image_picker_widget.dart';
import '../../widgets/entity_selectors.dart';
import '../../repositories/upload_repository.dart';
import '../../repositories/product_repository.dart';
import 'products/product_list.dart';
import 'products/pending_variant_widgets.dart';
import 'products/variant_widgets.dart';
import 'products/variant_generator_sheet.dart';
import 'products/discount_mode_button.dart';
class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  bool _showAddForm = false;
  Product? _editingProduct;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProductProvider>();
      provider.loadCategories();
      provider.loadBrands();
    });
  }

  void _startEditing(Product product) {
    setState(() {
      _editingProduct = product;
      _showAddForm = true;
    });
  }

  void _cancelEditing() {
    setState(() {
      _editingProduct = null;
      _showAddForm = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.products),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_showAddForm ? Icons.list : Icons.add),
            onPressed: () {
              setState(() {
                _showAddForm = !_showAddForm;
                if (!_showAddForm) _editingProduct = null;
              });
            },
            tooltip: _showAddForm ? l10n.viewProducts : l10n.addProduct,
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _showAddForm
            ? _ProductForm(
                product: _editingProduct,
                onCancel: _cancelEditing,
                onSaved: _cancelEditing,
              )
            : ProductList(onEdit: _startEditing),
      ),
    );
  }
}

class _ProductForm extends StatefulWidget {
  final Product? product;
  final VoidCallback onCancel;
  final VoidCallback onSaved;

  const _ProductForm({
    this.product,
    required this.onCancel,
    required this.onSaved,
  });

  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController(text: '0');
  final _discountController = TextEditingController();
  final _skuController = TextEditingController();
  int? _selectedCategoryId;
  int? _selectedBrandId;
  String? _selectedCategoryName;
  String? _selectedBrandName;
  String? _selectedCategoryImage;
  String? _selectedBrandImage;
  bool _isFeatured = false;
  bool _isLoading = false;
  List<ProductVariant> _variants = [];
  List<PendingVariant> _pendingVariants = []; // For new products
  bool _isLoadingVariants = false;

  // Discount
  bool _hasDiscount = false;
  String _discountInputMode = 'percentage'; // 'percentage' or 'salePrice'

  // Image upload
  File? _selectedImageFile;
  String? _currentImageUrl;
  String? _originalImageUrl; // Track original for deletion
  bool _isUploadingImage = false;
  bool _imageRemoved = false;

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      final p = widget.product!;
      _nameController.text = p.name;
      _descriptionController.text = p.description ?? '';
      _priceController.text = p.price.toString();
      _stockController.text = p.totalStock.toString();
      _currentImageUrl = p.imageUrl;
      _originalImageUrl = p.imageUrl; // Store original for deletion
      _skuController.text = p.sku ?? '';
      _selectedCategoryId = p.categoryId;
      _selectedBrandId = p.brandId;
      _selectedCategoryName = p.categoryName;
      _selectedBrandName = p.brandName;
      _isFeatured = p.isFeatured;
      _variants = List.from(p.variants);
      // Load category/brand images if needed
      if (_selectedCategoryId != null || _selectedBrandId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadCategoryBrandDetails();
        });
      }
      // Discount settings
      _hasDiscount = p.isOnSale;
      if (p.discountPercentage > 0) {
        _discountController.text = p.discountPercentage.toString();
        _discountInputMode = 'percentage';
      }
      // Load fresh variants from API
      _loadVariants();
    }
  }

  Future<void> _loadVariants() async {
    if (widget.product == null) return;

    setState(() => _isLoadingVariants = true);
    final productProvider = context.read<ProductProvider>();
    final variants = await productProvider.getVariants(widget.product!.id);
    if (mounted) {
      setState(() {
        _variants = variants;
        _isLoadingVariants = false;
      });
    }
  }

  Future<void> _loadCategoryBrandDetails() async {
    final repository = context.read<ProductRepository>();

    try {
      if (_selectedCategoryId != null) {
        final categories = await repository.getCategories();
        final category = categories.firstWhere(
          (c) => c.id == _selectedCategoryId,
          orElse: () => throw Exception('Category not found'),
        );
        if (mounted) {
          setState(() {
            _selectedCategoryName = category.name;
            _selectedCategoryImage = category.imageUrl;
          });
        }
      }

      if (_selectedBrandId != null) {
        final brands = await repository.getBrands();
        final brand = brands.firstWhere(
          (b) => b.id == _selectedBrandId,
          orElse: () => throw Exception('Brand not found'),
        );
        if (mounted) {
          setState(() {
            _selectedBrandName = brand.name;
            _selectedBrandImage = brand.logoUrl;
          });
        }
      }
    } catch (e) {
      // Keep existing values if fetch fails
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _discountController.dispose();
    _skuController.dispose();
    super.dispose();
  }

  void _onImageSelected(File? file) {
    setState(() {
      _selectedImageFile = file;
      if (file == null) {
        _imageRemoved = true;
      } else {
        _imageRemoved = false;
      }
    });
  }

  Widget _buildDiscountSection(BuildContext context) {
    final price = double.tryParse(_priceController.text) ?? 0;

    // Calculate preview values
    double discountPercent = 0;
    double salePrice = price;

    if (_hasDiscount && _discountController.text.isNotEmpty) {
      if (_discountInputMode == 'percentage') {
        discountPercent = double.tryParse(_discountController.text) ?? 0;
        salePrice = price * (1 - discountPercent / 100);
      } else {
        salePrice = double.tryParse(_discountController.text) ?? price;
        if (price > 0 && salePrice < price) {
          discountPercent = ((price - salePrice) / price) * 100;
        }
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.local_offer_outlined,
                  color: _hasDiscount
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Discount',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Spacer(),
                Switch(
                  value: _hasDiscount,
                  onChanged: (value) {
                    setState(() {
                      _hasDiscount = value;
                      if (!value) {
                        _discountController.clear();
                      }
                    });
                  },
                ),
              ],
            ),
            if (_hasDiscount) ...[
              const SizedBox(height: 12),
              // Mode selector
              Row(
                children: [
                  Expanded(
                    child: DiscountModeButton(
                      label: 'Percentage',
                      icon: Icons.percent,
                      isSelected: _discountInputMode == 'percentage',
                      onTap: () {
                        setState(() {
                          if (_discountInputMode != 'percentage') {
                            // Convert sale price to percentage
                            if (_discountController.text.isNotEmpty && price > 0) {
                              final currentSalePrice =
                                  double.tryParse(_discountController.text) ?? price;
                              final percent =
                                  ((price - currentSalePrice) / price) * 100;
                              _discountController.text =
                                  percent.toStringAsFixed(1);
                            }
                            _discountInputMode = 'percentage';
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DiscountModeButton(
                      label: 'Sale Price',
                      icon: Icons.attach_money,
                      isSelected: _discountInputMode == 'salePrice',
                      onTap: () {
                        setState(() {
                          if (_discountInputMode != 'salePrice') {
                            // Convert percentage to sale price
                            if (_discountController.text.isNotEmpty && price > 0) {
                              final percent =
                                  double.tryParse(_discountController.text) ?? 0;
                              final newSalePrice = price * (1 - percent / 100);
                              _discountController.text =
                                  newSalePrice.toStringAsFixed(2);
                            }
                            _discountInputMode = 'salePrice';
                          }
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Input field
              TextFormField(
                controller: _discountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: _discountInputMode == 'percentage'
                      ? 'Discount %'
                      : 'Sale Price',
                  prefixIcon: Icon(
                    _discountInputMode == 'percentage'
                        ? Icons.percent
                        : Icons.attach_money,
                  ),
                  hintText: _discountInputMode == 'percentage'
                      ? 'Enter discount percentage'
                      : 'Enter sale price',
                ),
                onChanged: (_) => setState(() {}),
                validator: (value) {
                  if (_hasDiscount &&
                      (value == null || value.trim().isEmpty)) {
                    return _discountInputMode == 'percentage'
                        ? 'Enter discount percentage'
                        : 'Enter sale price';
                  }
                  if (_hasDiscount && value != null && value.isNotEmpty) {
                    final num = double.tryParse(value);
                    if (num == null || num < 0) {
                      return 'Invalid value';
                    }
                    if (_discountInputMode == 'percentage' && num > 100) {
                      return 'Percentage must be 0-100';
                    }
                    if (_discountInputMode == 'salePrice' && num >= price) {
                      return 'Sale price must be less than original';
                    }
                  }
                  return null;
                },
              ),
              // Preview
              if (_discountController.text.isNotEmpty && discountPercent > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer
                        .withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text(
                            'Original',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            '\$${price.toStringAsFixed(2)}',
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            'Discount',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            '-${discountPercent.toStringAsFixed(1)}%',
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            'Final',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            '\$${salePrice.toStringAsFixed(2)}',
                            style:
                                Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _selectCategory() async {
    final selected = await EntitySelectors.showCategorySelector(
      context: context,
      selectedId: _selectedCategoryId?.toString(),
    );

    if (selected != null) {
      setState(() {
        _selectedCategoryId = int.tryParse(selected.id);
        _selectedCategoryName = selected.name;
        _selectedCategoryImage = selected.imageUrl;
      });
    }
  }

  Future<void> _selectBrand() async {
    final selected = await EntitySelectors.showBrandSelector(
      context: context,
      selectedId: _selectedBrandId?.toString(),
    );

    if (selected != null) {
      setState(() {
        _selectedBrandId = int.tryParse(selected.id);
        _selectedBrandName = selected.name;
        _selectedBrandImage = selected.imageUrl;
      });
    }
  }

  void _clearCategory() {
    setState(() {
      _selectedCategoryId = null;
      _selectedCategoryName = null;
      _selectedCategoryImage = null;
    });
  }

  void _clearBrand() {
    setState(() {
      _selectedBrandId = null;
      _selectedBrandName = null;
      _selectedBrandImage = null;
    });
  }

  Future<void> _submitProduct() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final productProvider = context.read<ProductProvider>();
      final uploadRepository = context.read<UploadRepository>();
      final l10n = AppLocalizations.of(context)!;

      final name = _nameController.text.trim();
      final description = _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim();
      final price = double.parse(_priceController.text);
      // Calculate discount percentage
      double discountPercentage = 0;
      if (_hasDiscount && _discountController.text.trim().isNotEmpty) {
        if (_discountInputMode == 'percentage') {
          discountPercentage = double.tryParse(_discountController.text) ?? 0;
        } else {
          // Sale price mode - calculate percentage from sale price
          final salePrice = double.tryParse(_discountController.text) ?? price;
          if (price > 0 && salePrice < price) {
            discountPercentage = ((price - salePrice) / price) * 100;
          }
        }
      }
      // Stock calculation:
      // - If product has custom variants, sum their stocks
      // - If no custom variants, use the stock field value (for the Default variant)
      final hasCustomVariants = isEditing
          ? _variants.where((v) => v.name != 'Default').isNotEmpty
          : _pendingVariants.isNotEmpty;
      final int stock;
      if (hasCustomVariants) {
        stock = isEditing
            ? _variants.fold<int>(0, (sum, v) => sum + v.stock)
            : _pendingVariants.fold<int>(0, (sum, v) => sum + v.stock);
      } else {
        stock = int.tryParse(_stockController.text) ?? 0;
      }
      final sku = _skuController.text.trim().isEmpty
          ? null
          : _skuController.text.trim();

      // Handle image upload
      String? imageUrl = _currentImageUrl;
      String? oldImageToDelete;

      if (_selectedImageFile != null) {
        try {
          setState(() => _isUploadingImage = true);
          imageUrl = await uploadRepository.uploadImage(
            _selectedImageFile!,
            UploadType.product,
          );
          // Mark old image for deletion after successful upload
          if (_originalImageUrl != null && _originalImageUrl != imageUrl) {
            oldImageToDelete = _originalImageUrl;
          }
          setState(() => _isUploadingImage = false);
        } catch (e) {
          setState(() {
            _isUploadingImage = false;
            _isLoading = false;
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
      } else if (_imageRemoved) {
        // Mark old image for deletion when explicitly removed
        if (_originalImageUrl != null) {
          oldImageToDelete = _originalImageUrl;
        }
        imageUrl = null;
      }

      Product? result;
      if (isEditing) {
        result = await productProvider.updateProduct(
          id: widget.product!.id,
          name: name,
          description: description,
          price: price,
          stock: stock,
          imageUrl: imageUrl,
          sku: sku,
          categoryId: _selectedCategoryId,
          brandId: _selectedBrandId,
          isFeatured: _isFeatured,
          isActive: true,
          isOnSale: _hasDiscount,
          discountPercentage: discountPercentage,
        );
      } else {
        result = await productProvider.createProduct(
          name: name,
          description: description,
          price: price,
          stock: stock,
          imageUrl: imageUrl,
          sku: sku,
          categoryId: _selectedCategoryId,
          brandId: _selectedBrandId,
          isFeatured: _isFeatured,
          isOnSale: _hasDiscount,
          discountPercentage: discountPercentage,
        );
      }

      // Create pending variants for new products
      if (result != null && !isEditing && _pendingVariants.isNotEmpty) {
        for (final pv in _pendingVariants) {
          await productProvider.createVariant(
            productId: result.id,
            name: pv.name,
            sku: pv.sku,
            price: pv.price,
            stock: pv.stock,
            isActive: pv.isActive,
            attributeValueIds: pv.attributeValueIds,
          );
        }
      }

      setState(() => _isLoading = false);

      if (result != null && mounted) {
        // Delete old image from R2 after successful save
        if (oldImageToDelete != null) {
          try {
            await uploadRepository.deleteImage(oldImageToDelete);
          } catch (e) {
            // Log error but don't fail the operation
            debugPrint('Failed to delete old image: $e');
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing
                ? 'Product updated successfully!'
                : l10n.productAdded(name)),
          ),
        );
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
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEditing ? l10n.edit : l10n.addProduct,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        if (isEditing)
                          TextButton(
                            onPressed: widget.onCancel,
                            child: Text(l10n.cancel),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: '${l10n.productName} *',
                        prefixIcon: const Icon(Icons.inventory_2_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.pleaseEnterProductName;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: l10n.description,
                        prefixIcon: const Icon(Icons.description_outlined),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      decoration: InputDecoration(
                        labelText: _variants.isNotEmpty || _pendingVariants.isNotEmpty
                            ? 'Base Price *'
                            : '${l10n.price} *',
                        prefixIcon: const Icon(Icons.attach_money),
                        helperText: _variants.isNotEmpty || _pendingVariants.isNotEmpty
                            ? 'Default price for variants without custom price'
                            : null,
                        helperMaxLines: 2,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.pleaseEnterPrice;
                        }
                        final price = double.tryParse(value);
                        if (price == null || price <= 0) {
                          return l10n.pleaseEnterValidPrice;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Discount Section
                    _buildDiscountSection(context),
                    const SizedBox(height: 16),
                    // Stock field - only show if no custom variants
                    if (_variants.where((v) => v.name != 'Default').isEmpty &&
                        _pendingVariants.isEmpty)
                      TextFormField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: '${l10n.stock} *',
                          prefixIcon: const Icon(Icons.inventory_outlined),
                          hintText: 'Enter stock quantity',
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.pleaseEnterStock;
                          }
                          final stock = int.tryParse(value);
                          if (stock == null || stock < 0) {
                            return l10n.pleaseEnterValidStock;
                          }
                          return null;
                        },
                      ),
                    if (_variants.where((v) => v.name != 'Default').isEmpty &&
                        _pendingVariants.isEmpty)
                      const SizedBox(height: 16),
                    TextFormField(
                      controller: _skuController,
                      decoration: const InputDecoration(
                        labelText: 'SKU',
                        prefixIcon: Icon(Icons.qr_code_outlined),
                        hintText: 'Product base SKU',
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Image Picker
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ImagePickerWidget(
                          currentImageUrl: _imageRemoved ? null : _currentImageUrl,
                          onImageSelected: _onImageSelected,
                          size: 100,
                          placeholder: 'Product Image',
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.imageUrl,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _selectedImageFile != null
                                    ? 'New image selected'
                                    : _imageRemoved
                                        ? 'Image removed'
                                        : _currentImageUrl != null
                                            ? 'Tap to change'
                                            : 'Tap to add image',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              if (_isUploadingImage) ...[
                                const SizedBox(height: 8),
                                const LinearProgressIndicator(),
                                const SizedBox(height: 4),
                                Text(
                                  'Uploading...',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Category Selector
                    SelectionTile(
                      label: l10n.categories,
                      value: _selectedCategoryName,
                      placeholder: 'Select Category',
                      icon: Icons.category_outlined,
                      imageUrl: _selectedCategoryImage,
                      onTap: _selectCategory,
                      onClear: _selectedCategoryId != null ? _clearCategory : null,
                    ),
                    const SizedBox(height: 16),
                    // Brand Selector
                    SelectionTile(
                      label: l10n.brands,
                      value: _selectedBrandName,
                      placeholder: 'Select Brand',
                      icon: Icons.branding_watermark_outlined,
                      imageUrl: _selectedBrandImage,
                      onTap: _selectBrand,
                      onClear: _selectedBrandId != null ? _clearBrand : null,
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('Featured Product'),
                      subtitle: const Text('Show in featured section'),
                      value: _isFeatured,
                      onChanged: (value) {
                        setState(() => _isFeatured = value);
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _isLoading ? null : _submitProduct,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(isEditing ? l10n.save : l10n.addProduct),
                    ),
                  ],
                ),
              ),
            ),
            // Variants Section (for both new and existing products)
            const SizedBox(height: 16),
            _buildVariantsSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildVariantsSection(BuildContext context) {
    // Filter out the default variant (managed via product fields) for existing products
    final customVariants = isEditing
        ? _variants.where((v) => v.name != 'Default').toList()
        : <ProductVariant>[];
    final hasCustomVariants = isEditing ? customVariants.isNotEmpty : _pendingVariants.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        'Variants',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (!isEditing && _pendingVariants.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Pending',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.orange.shade800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _showAddVariantDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showVariantGenerator(context),
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: const Text('Generate Variants'),
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoadingVariants && isEditing)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (!hasCustomVariants)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.style_outlined,
                        size: 48,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isEditing ? 'Using default variant' : 'No variants yet',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isEditing
                            ? 'Stock & price managed above. Add variants for sizes, colors, etc.'
                            : 'Add variants like sizes, colors, etc.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              )
            else if (isEditing)
              // Existing product: show custom variants (excluding Default)
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: customVariants.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final variant = customVariants[index];
                  return VariantListTile(
                    variant: variant,
                    onEdit: () => _showEditVariantDialog(context, variant),
                    onDelete: () => _confirmDeleteVariant(context, variant),
                  );
                },
              )
            else
              // New product: show pending variants
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _pendingVariants.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final pv = _pendingVariants[index];
                  return PendingVariantListTile(
                    variant: pv,
                    onEdit: () => _showEditPendingVariantDialog(context, index),
                    onDelete: () => _deletePendingVariant(index),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showVariantGenerator(BuildContext context) {
    final basePrice = double.tryParse(_priceController.text) ?? 0;
    final baseSku = _skuController.text.trim();
    // Stock is managed at variant level, default to 0 for new variants
    const baseStock = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => VariantGeneratorSheet(
        basePrice: basePrice,
        baseSku: baseSku,
        baseStock: baseStock,
        productId: isEditing ? widget.product!.id : null,
        onGenerated: (variants) async {
          if (isEditing) {
            // For existing products, create variants via API
            final productProvider = context.read<ProductProvider>();
            for (final pv in variants) {
              await productProvider.createVariant(
                productId: widget.product!.id,
                name: pv.name,
                sku: pv.sku,
                price: pv.price,
                stock: pv.stock,
                isActive: pv.isActive,
                attributeValueIds: pv.attributeValueIds,
              );
            }
            _loadVariants();
          } else {
            // For new products, add to pending list
            setState(() => _pendingVariants.addAll(variants));
          }
          Navigator.pop(ctx);
        },
      ),
    );
  }

  void _showAddVariantDialog(BuildContext context) {
    final basePrice = double.tryParse(_priceController.text) ?? 0;

    if (isEditing) {
      // Existing product: create via API
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (context) => VariantFormSheet(
          productId: widget.product!.id,
          basePrice: widget.product!.price,
          onSaved: () {
            _loadVariants();
            Navigator.pop(context);
          },
        ),
      );
    } else {
      // New product: add to pending list
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => PendingVariantFormSheet(
          basePrice: basePrice,
          onSaved: (variant) {
            setState(() => _pendingVariants.add(variant));
            Navigator.pop(ctx);
          },
        ),
      );
    }
  }

  void _showEditVariantDialog(BuildContext context, ProductVariant variant) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => VariantFormSheet(
        productId: widget.product!.id,
        basePrice: widget.product!.price,
        variant: variant,
        onSaved: () {
          _loadVariants();
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showEditPendingVariantDialog(BuildContext context, int index) {
    final basePrice = double.tryParse(_priceController.text) ?? 0;
    final variant = _pendingVariants[index];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => PendingVariantFormSheet(
        basePrice: basePrice,
        variant: variant,
        onSaved: (updated) {
          setState(() => _pendingVariants[index] = updated);
          Navigator.pop(ctx);
        },
      ),
    );
  }

  void _deletePendingVariant(int index) {
    setState(() => _pendingVariants.removeAt(index));
  }

  void _confirmDeleteVariant(BuildContext context, ProductVariant variant) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete),
        content: Text('Delete variant "${variant.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final productProvider = context.read<ProductProvider>();
              final success = await productProvider.deleteVariant(
                productId: widget.product!.id,
                variantId: variant.id,
              );
              if (success) {
                _loadVariants();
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
