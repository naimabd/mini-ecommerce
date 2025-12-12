import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers/product_provider.dart';
import '../../models/category.dart' as models;
import '../../widgets/image_picker_widget.dart';
import '../../repositories/upload_repository.dart';

class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  bool _showAddForm = false;
  models.Category? _editingCategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadCategories();
    });
  }

  void _startEditing(models.Category category) {
    setState(() {
      _editingCategory = category;
      _showAddForm = true;
    });
  }

  void _cancelEditing() {
    setState(() {
      _editingCategory = null;
      _showAddForm = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categories),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_showAddForm ? Icons.list : Icons.add),
            onPressed: () {
              setState(() {
                _showAddForm = !_showAddForm;
                if (!_showAddForm) _editingCategory = null;
              });
            },
            tooltip: _showAddForm ? 'View Categories' : 'Add Category',
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _showAddForm
            ? _CategoryForm(
                category: _editingCategory,
                onCancel: _cancelEditing,
                onSaved: _cancelEditing,
              )
            : _CategoryList(onEdit: _startEditing),
      ),
    );
  }
}

class _CategoryForm extends StatefulWidget {
  final models.Category? category;
  final VoidCallback onCancel;
  final VoidCallback onSaved;

  const _CategoryForm({
    this.category,
    required this.onCancel,
    required this.onSaved,
  });

  @override
  State<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<_CategoryForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _sortOrderController = TextEditingController(text: '0');
  bool _isLoading = false;

  // Image upload
  File? _selectedImageFile;
  String? _currentImageUrl;
  bool _isUploadingImage = false;
  bool _imageRemoved = false;

  bool get isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      final c = widget.category!;
      _nameController.text = c.name;
      _descriptionController.text = c.description ?? '';
      _currentImageUrl = c.imageUrl;
      _sortOrderController.text = (c.sortOrder ?? 0).toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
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

  Future<void> _submitCategory() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final productProvider = context.read<ProductProvider>();
      final uploadRepository = context.read<UploadRepository>();

      final name = _nameController.text.trim();
      final description = _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim();
      final sortOrder = int.tryParse(_sortOrderController.text) ?? 0;

      // Handle image upload
      String? imageUrl = _currentImageUrl;
      if (_selectedImageFile != null) {
        try {
          setState(() => _isUploadingImage = true);
          imageUrl = await uploadRepository.uploadImage(
            _selectedImageFile!,
            UploadType.category,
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

      dynamic result;
      if (isEditing) {
        result = await productProvider.updateCategory(
          id: widget.category!.id,
          name: name,
          description: description,
          imageUrl: imageUrl,
          sortOrder: sortOrder,
        );
      } else {
        result = await productProvider.createCategory(
          name: name,
          description: description,
          imageUrl: imageUrl,
          sortOrder: sortOrder,
        );
      }

      setState(() => _isLoading = false);

      if (result != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing
                ? 'Category updated successfully!'
                : 'Category "$name" added successfully!'),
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
                          isEditing ? 'Edit Category' : 'Add Category',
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
                        labelText: 'Category Name *',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter category name';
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
                    // Image Picker
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ImagePickerWidget(
                          currentImageUrl: _imageRemoved ? null : _currentImageUrl,
                          onImageSelected: _onImageSelected,
                          size: 100,
                          placeholder: 'Category Image',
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
                    TextFormField(
                      controller: _sortOrderController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Sort Order',
                        prefixIcon: Icon(Icons.sort_outlined),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _isLoading ? null : _submitCategory,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(isEditing ? l10n.save : 'Add Category'),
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

class _CategoryList extends StatelessWidget {
  final void Function(models.Category) onEdit;

  const _CategoryList({required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        final categories = productProvider.categories;

        if (categories.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.category_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                const Text('No categories yet'),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => productProvider.loadCategories(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return _CategoryCard(
                category: category,
                onEdit: () => onEdit(category),
                onDelete: () =>
                    _confirmDelete(context, productProvider, category),
              );
            },
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, ProductProvider provider,
      models.Category category) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete),
        content: Text('Are you sure you want to delete "${category.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.deleteCategory(category.id);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Category deleted')),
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

class _CategoryCard extends StatelessWidget {
  final models.Category category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryCard({
    required this.category,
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
          child: category.imageUrl != null
              ? Image.network(
                  category.imageUrl!,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 50,
                    height: 50,
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.image_not_supported_outlined),
                  ),
                )
              : Container(
                  width: 50,
                  height: 50,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Icon(Icons.category_outlined),
                ),
        ),
        title: Text(
          category.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: category.description != null
            ? Text(
                category.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            : null,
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
