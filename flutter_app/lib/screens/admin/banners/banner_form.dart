import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../providers/product_provider.dart';
import '../../../models/banner.dart' as models;
import '../../../widgets/image_picker_widget.dart';
import '../../../widgets/entity_selectors.dart';
import '../../../repositories/upload_repository.dart';
import '../../../repositories/product_repository.dart';

/// Form widget for adding or editing a banner
class BannerForm extends StatefulWidget {
  final models.Banner? banner;
  final VoidCallback onCancel;
  final VoidCallback onSaved;

  const BannerForm({
    super.key,
    this.banner,
    required this.onCancel,
    required this.onSaved,
  });

  @override
  State<BannerForm> createState() => _BannerFormState();
}

class _BannerFormState extends State<BannerForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _sortOrderController = TextEditingController(text: '0');
  bool _isLoading = false;
  bool _isActive = true;

  // Image upload
  File? _selectedImageFile;
  String? _currentImageUrl;
  bool _isUploadingImage = false;
  bool _imageRemoved = false;

  // Colors
  Color _backgroundColor = Colors.blue;
  Color _textColor = Colors.white;

  // Link type and value
  models.BannerLinkType _linkType = models.BannerLinkType.none;
  String? _linkValue;
  String? _linkDisplayName; // For showing selected item name

  // Date range
  DateTime? _startDate;
  DateTime? _endDate;

  bool get isEditing => widget.banner != null;

  @override
  void initState() {
    super.initState();
    if (widget.banner != null) {
      final b = widget.banner!;
      _titleController.text = b.title ?? '';
      _subtitleController.text = b.subtitle ?? '';
      _currentImageUrl = b.imageUrl;
      _backgroundColor = _parseColor(b.backgroundColor, Colors.blue);
      _textColor = _parseColor(b.textColor, Colors.white);
      _linkType = b.linkType;
      _linkValue = b.linkValue;
      _sortOrderController.text = b.sortOrder.toString();
      _isActive = b.isActive;
      _startDate = b.startDate;
      _endDate = b.endDate;

      // When editing, fetch the actual entity name
      if (_linkValue != null && _linkType != models.BannerLinkType.none) {
        _linkDisplayName = 'Loading...';
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadLinkDisplayName();
        });
      }
    }
  }

  Future<void> _loadLinkDisplayName() async {
    if (_linkValue == null || _linkType == models.BannerLinkType.none) return;

    final repository = context.read<ProductRepository>();
    String? displayName;

    try {
      switch (_linkType) {
        case models.BannerLinkType.product:
          final productId = int.tryParse(_linkValue!);
          if (productId != null) {
            final product = await repository.getProductById(productId);
            displayName = product.name;
          }
          break;
        case models.BannerLinkType.category:
          final categories = await repository.getCategories();
          final category = categories.firstWhere(
            (c) => c.id.toString() == _linkValue,
            orElse: () => throw Exception('Category not found'),
          );
          displayName = category.name;
          break;
        case models.BannerLinkType.brand:
          final brands = await repository.getBrands();
          final brand = brands.firstWhere(
            (b) => b.id.toString() == _linkValue,
            orElse: () => throw Exception('Brand not found'),
          );
          displayName = brand.name;
          break;
        default:
          break;
      }
    } catch (e) {
      displayName = 'ID: $_linkValue';
    }

    if (mounted && displayName != null) {
      setState(() {
        _linkDisplayName = displayName;
      });
    }
  }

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

  String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _sortOrderController.dispose();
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

  Future<void> _pickColor(bool isBackground) async {
    Color pickerColor = isBackground ? _backgroundColor : _textColor;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isBackground ? 'Background Color' : 'Text Color'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: pickerColor,
            onColorChanged: (color) => pickerColor = color,
            enableAlpha: false,
            labelTypes: const [],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                if (isBackground) {
                  _backgroundColor = pickerColor;
                } else {
                  _textColor = pickerColor;
                }
              });
              Navigator.pop(context);
            },
            child: const Text('Select'),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(bool isStart) async {
    final initialDate = isStart
        ? (_startDate ?? DateTime.now())
        : (_endDate ?? DateTime.now().add(const Duration(days: 30)));

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _showLinkTypeSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Select Link Type',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.block),
              title: const Text('None'),
              subtitle: const Text('No action when tapped'),
              selected: _linkType == models.BannerLinkType.none,
              onTap: () {
                setState(() {
                  _linkType = models.BannerLinkType.none;
                  _linkValue = null;
                  _linkDisplayName = null;
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.shopping_bag_outlined),
              title: const Text('Product'),
              subtitle: const Text('Open a product page'),
              selected: _linkType == models.BannerLinkType.product,
              onTap: () {
                Navigator.pop(context);
                _showProductSelectionSheet();
              },
            ),
            ListTile(
              leading: const Icon(Icons.category_outlined),
              title: const Text('Category'),
              subtitle: const Text('Open a category'),
              selected: _linkType == models.BannerLinkType.category,
              onTap: () {
                Navigator.pop(context);
                _showCategorySelectionSheet();
              },
            ),
            ListTile(
              leading: const Icon(Icons.branding_watermark_outlined),
              title: const Text('Brand'),
              subtitle: const Text('Open a brand page'),
              selected: _linkType == models.BannerLinkType.brand,
              onTap: () {
                Navigator.pop(context);
                _showBrandSelectionSheet();
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _showProductSelectionSheet() async {
    final selected = await EntitySelectors.showProductSelector(
      context: context,
      selectedId: _linkType == models.BannerLinkType.product ? _linkValue : null,
    );

    if (selected != null) {
      setState(() {
        _linkType = models.BannerLinkType.product;
        _linkValue = selected.id;
        _linkDisplayName = selected.name;
      });
    }
  }

  Future<void> _showCategorySelectionSheet() async {
    final selected = await EntitySelectors.showCategorySelector(
      context: context,
      selectedId: _linkType == models.BannerLinkType.category ? _linkValue : null,
    );

    if (selected != null) {
      setState(() {
        _linkType = models.BannerLinkType.category;
        _linkValue = selected.id;
        _linkDisplayName = selected.name;
      });
    }
  }

  Future<void> _showBrandSelectionSheet() async {
    final selected = await EntitySelectors.showBrandSelector(
      context: context,
      selectedId: _linkType == models.BannerLinkType.brand ? _linkValue : null,
    );

    if (selected != null) {
      setState(() {
        _linkType = models.BannerLinkType.brand;
        _linkValue = selected.id;
        _linkDisplayName = selected.name;
      });
    }
  }

  Future<void> _submitBanner() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final productProvider = context.read<ProductProvider>();
      final uploadRepository = context.read<UploadRepository>();

      final title = _titleController.text.trim();
      final subtitle = _subtitleController.text.trim().isEmpty
          ? null
          : _subtitleController.text.trim();
      final sortOrder = int.tryParse(_sortOrderController.text) ?? 0;

      // Handle image upload
      String? imageUrl = _currentImageUrl;
      if (_selectedImageFile != null) {
        try {
          setState(() => _isUploadingImage = true);
          imageUrl = await uploadRepository.uploadImage(
            _selectedImageFile!,
            UploadType.banner,
          );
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
        imageUrl = null;
      }

      // Convert linkType to string for API
      String? linkTypeStr;
      switch (_linkType) {
        case models.BannerLinkType.product:
          linkTypeStr = 'PRODUCT';
          break;
        case models.BannerLinkType.category:
          linkTypeStr = 'CATEGORY';
          break;
        case models.BannerLinkType.brand:
          linkTypeStr = 'BRAND';
          break;
        case models.BannerLinkType.url:
          linkTypeStr = 'URL';
          break;
        case models.BannerLinkType.none:
          linkTypeStr = 'NONE';
          break;
      }

      dynamic result;
      if (isEditing) {
        result = await productProvider.updateBanner(
          id: widget.banner!.id,
          title: title,
          subtitle: subtitle,
          imageUrl: imageUrl,
          backgroundColor: _colorToHex(_backgroundColor),
          textColor: _colorToHex(_textColor),
          linkType: linkTypeStr,
          linkValue: _linkValue,
          sortOrder: sortOrder,
          isActive: _isActive,
          startDate: _startDate,
          endDate: _endDate,
        );
      } else {
        result = await productProvider.createBanner(
          title: title,
          subtitle: subtitle,
          imageUrl: imageUrl,
          backgroundColor: _colorToHex(_backgroundColor),
          textColor: _colorToHex(_textColor),
          linkType: linkTypeStr,
          linkValue: _linkValue,
          sortOrder: sortOrder,
          isActive: _isActive,
          startDate: _startDate,
          endDate: _endDate,
        );
      }

      setState(() => _isLoading = false);

      if (result != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing
                ? 'Banner updated successfully!'
                : 'Banner "$title" added successfully!'),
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

  String _getLinkTypeLabel() {
    switch (_linkType) {
      case models.BannerLinkType.none:
        return 'None';
      case models.BannerLinkType.product:
        return 'Product';
      case models.BannerLinkType.category:
        return 'Category';
      case models.BannerLinkType.brand:
        return 'Brand';
      case models.BannerLinkType.url:
        return 'URL';
    }
  }

  IconData _getLinkTypeIcon() {
    switch (_linkType) {
      case models.BannerLinkType.none:
        return Icons.block;
      case models.BannerLinkType.product:
        return Icons.shopping_bag_outlined;
      case models.BannerLinkType.category:
        return Icons.category_outlined;
      case models.BannerLinkType.brand:
        return Icons.branding_watermark_outlined;
      case models.BannerLinkType.url:
        return Icons.link;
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
                          isEditing ? 'Edit Banner' : 'Add Banner',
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

                    // Title
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Banner Title *',
                        prefixIcon: Icon(Icons.title_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter banner title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Subtitle
                    TextFormField(
                      controller: _subtitleController,
                      decoration: const InputDecoration(
                        labelText: 'Subtitle',
                        prefixIcon: Icon(Icons.subtitles_outlined),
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
                          size: 120,
                          placeholder: 'Banner Image',
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Banner Image',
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

                    // Colors
                    Text(
                      'Colors',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _pickColor(true),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _backgroundColor,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.format_color_fill,
                                      color: _backgroundColor.computeLuminance() > 0.5
                                          ? Colors.black
                                          : Colors.white),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Background',
                                    style: TextStyle(
                                      color: _backgroundColor.computeLuminance() > 0.5
                                          ? Colors.black
                                          : Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: () => _pickColor(false),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _textColor,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.format_color_text,
                                      color: _textColor.computeLuminance() > 0.5
                                          ? Colors.black
                                          : Colors.white),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Text',
                                    style: TextStyle(
                                      color: _textColor.computeLuminance() > 0.5
                                          ? Colors.black
                                          : Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Link Action
                    Text(
                      'Link Action',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _showLinkTypeSheet,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _getLinkTypeIcon(),
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _getLinkTypeLabel(),
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                  if (_linkDisplayName != null)
                                    Text(
                                      _linkDisplayName!,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: Theme.of(context).colorScheme.primary,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: Colors.grey[400],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Schedule (optional)
                    Text(
                      'Schedule (Optional)',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _selectDate(true),
                            icon: const Icon(Icons.calendar_today, size: 18),
                            label: Text(
                              _startDate != null
                                  ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
                                  : 'Start',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _selectDate(false),
                            icon: const Icon(Icons.event, size: 18),
                            label: Text(
                              _endDate != null
                                  ? '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'
                                  : 'End',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_startDate != null || _endDate != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: TextButton(
                          onPressed: () {
                            setState(() {
                              _startDate = null;
                              _endDate = null;
                            });
                          },
                          child: const Text('Clear Dates'),
                        ),
                      ),
                    const SizedBox(height: 16),

                    // Sort Order
                    TextFormField(
                      controller: _sortOrderController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Sort Order',
                        prefixIcon: Icon(Icons.sort_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Active toggle
                    SwitchListTile(
                      title: const Text('Active'),
                      subtitle: const Text('Show this banner to customers'),
                      value: _isActive,
                      onChanged: (value) => setState(() => _isActive = value),
                      contentPadding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 16),

                    // Preview
                    Text(
                      'Preview',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 8),
                    _buildPreview(),
                    const SizedBox(height: 24),

                    FilledButton(
                      onPressed: _isLoading ? null : _submitBanner,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(isEditing ? l10n.save : 'Add Banner'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview() {
    final hasImage = _selectedImageFile != null ||
        (_currentImageUrl != null && !_imageRemoved);

    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (hasImage)
            Positioned.fill(
              child: _selectedImageFile != null
                  ? Image.file(
                      _selectedImageFile!,
                      fit: BoxFit.cover,
                    )
                  : Image.network(
                      _currentImageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox(),
                    ),
            ),
          if (_titleController.text.isNotEmpty ||
              _subtitleController.text.isNotEmpty)
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_titleController.text.isNotEmpty)
                    Text(
                      _titleController.text,
                      style: TextStyle(
                        color: _textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  if (_subtitleController.text.isNotEmpty)
                    Text(
                      _subtitleController.text,
                      style: TextStyle(
                        color: _textColor.withAlpha(230),
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
