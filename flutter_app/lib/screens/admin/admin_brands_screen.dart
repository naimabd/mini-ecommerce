import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers/product_provider.dart';
import '../../models/brand.dart';
import '../../widgets/image_picker_widget.dart';
import '../../widgets/network_image_or_svg.dart';
import '../../repositories/upload_repository.dart';

class AdminBrandsScreen extends StatefulWidget {
  const AdminBrandsScreen({super.key});

  @override
  State<AdminBrandsScreen> createState() => _AdminBrandsScreenState();
}

class _AdminBrandsScreenState extends State<AdminBrandsScreen> {
  bool _showAddForm = false;
  Brand? _editingBrand;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadBrands();
    });
  }

  void _startEditing(Brand brand) {
    setState(() {
      _editingBrand = brand;
      _showAddForm = true;
    });
  }

  void _cancelEditing() {
    setState(() {
      _editingBrand = null;
      _showAddForm = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.brands),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_showAddForm ? Icons.list : Icons.add),
            onPressed: () {
              setState(() {
                _showAddForm = !_showAddForm;
                if (!_showAddForm) _editingBrand = null;
              });
            },
            tooltip: _showAddForm ? 'View Brands' : 'Add Brand',
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _showAddForm
            ? _BrandForm(
                brand: _editingBrand,
                onCancel: _cancelEditing,
                onSaved: _cancelEditing,
              )
            : _BrandList(onEdit: _startEditing),
      ),
    );
  }
}

class _BrandForm extends StatefulWidget {
  final Brand? brand;
  final VoidCallback onCancel;
  final VoidCallback onSaved;

  const _BrandForm({
    this.brand,
    required this.onCancel,
    required this.onSaved,
  });

  @override
  State<_BrandForm> createState() => _BrandFormState();
}

class _BrandFormState extends State<_BrandForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _isLoading = false;

  // Image upload
  File? _selectedImageFile;
  String? _currentLogoUrl;
  bool _isUploadingImage = false;
  bool _imageRemoved = false;

  bool get isEditing => widget.brand != null;

  @override
  void initState() {
    super.initState();
    if (widget.brand != null) {
      final b = widget.brand!;
      _nameController.text = b.name;
      _currentLogoUrl = b.logoUrl;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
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

  Future<void> _submitBrand() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final productProvider = context.read<ProductProvider>();
      final uploadRepository = context.read<UploadRepository>();

      final name = _nameController.text.trim();

      // Handle image upload
      String? logoUrl = _currentLogoUrl;
      if (_selectedImageFile != null) {
        try {
          setState(() => _isUploadingImage = true);
          logoUrl = await uploadRepository.uploadImage(
            _selectedImageFile!,
            UploadType.brand,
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
        logoUrl = null;
      }

      dynamic result;
      if (isEditing) {
        result = await productProvider.updateBrand(
          id: widget.brand!.id,
          name: name,
          logoUrl: logoUrl,
        );
      } else {
        result = await productProvider.createBrand(
          name: name,
          logoUrl: logoUrl,
        );
      }

      setState(() => _isLoading = false);

      if (result != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing
                ? 'Brand updated successfully!'
                : 'Brand "$name" added successfully!'),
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
                          isEditing ? 'Edit Brand' : 'Add Brand',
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
                      decoration: const InputDecoration(
                        labelText: 'Brand Name *',
                        prefixIcon: Icon(Icons.branding_watermark_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter brand name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Image Picker
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ImagePickerWidget(
                          currentImageUrl: _imageRemoved ? null : _currentLogoUrl,
                          onImageSelected: _onImageSelected,
                          size: 100,
                          placeholder: 'Brand Logo',
                          isCircular: true,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Logo',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _selectedImageFile != null
                                    ? 'New logo selected'
                                    : _imageRemoved
                                        ? 'Logo removed'
                                        : _currentLogoUrl != null
                                            ? 'Tap to change'
                                            : 'Tap to add logo',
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
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _isLoading ? null : _submitBrand,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(isEditing ? l10n.save : 'Add Brand'),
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
}

class _BrandList extends StatelessWidget {
  final void Function(Brand) onEdit;

  const _BrandList({required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        final brands = productProvider.brands;

        if (brands.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.branding_watermark_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                const Text('No brands yet'),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => productProvider.loadBrands(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: brands.length,
            itemBuilder: (context, index) {
              final brand = brands[index];
              return _BrandCard(
                brand: brand,
                onEdit: () => onEdit(brand),
                onDelete: () => _confirmDelete(context, productProvider, brand),
              );
            },
          ),
        );
      },
    );
  }

  void _confirmDelete(
      BuildContext context, ProductProvider provider, Brand brand) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete),
        content: Text('Are you sure you want to delete "${brand.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.deleteBrand(brand.id);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Brand deleted')),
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

class _BrandCard extends StatelessWidget {
  final Brand brand;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BrandCard({
    required this.brand,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: brand.logoUrl != null
              ? AspectRatio(
                  aspectRatio: 1,
                  child: NetworkImageOrSvg(
                    url: brand.logoUrl!,
                    width: 50,
                    height: 50,
                    fit: BoxFit.contain,
                    errorWidget: Container(
                      width: 50,
                      height: 50,
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.image_not_supported_outlined),
                    ),
                  ),
                )
              : Container(
                  width: 50,
                  height: 50,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Icon(Icons.branding_watermark_outlined),
                ),
        ),
        title: Text(
          brand.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  const Icon(Icons.edit_outlined),
                  const SizedBox(width: 8),
                  Text(l10n.edit),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outlined,
                      color: Theme.of(context).colorScheme.error),
                  const SizedBox(width: 8),
                  Text(l10n.delete,
                      style:
                          TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
