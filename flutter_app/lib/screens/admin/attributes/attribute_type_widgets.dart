import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../providers/attribute_provider.dart';
import '../../../models/attribute_type.dart';

/// List widget displaying all attribute types
class AttributeTypesList extends StatelessWidget {
  final void Function(AttributeType) onSelect;

  const AttributeTypesList({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Consumer<AttributeProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.attributeTypes.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final types = provider.attributeTypes;

        if (types.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.tune_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                const Text('No attribute types yet'),
                const SizedBox(height: 8),
                const Text(
                  'Add types like Color, Size, Storage, etc.',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadAttributeTypes(refresh: true),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: types.length,
            itemBuilder: (context, index) {
              final type = types[index];
              return AttributeTypeCard(
                type: type,
                onTap: () => onSelect(type),
                onEdit: () => _showEditTypeDialog(context, type),
                onDelete: () => _confirmDeleteType(context, provider, type),
              );
            },
          ),
        );
      },
    );
  }

  void _showEditTypeDialog(BuildContext context, AttributeType type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => AttributeTypeForm(
        type: type,
        onSaved: () => Navigator.pop(ctx),
      ),
    );
  }

  void _confirmDeleteType(
      BuildContext context, AttributeProvider provider, AttributeType type) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(
            'Are you sure you want to delete "${type.displayName}"?\n\nThis will also delete all values associated with this type.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.deleteAttributeType(type.id);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Attribute type deleted')),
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

/// Card widget for displaying an attribute type
class AttributeTypeCard extends StatelessWidget {
  final AttributeType type;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AttributeTypeCard({
    super.key,
    required this.type,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getIconForType(type.name),
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          type.displayName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          'Internal: ${type.name}',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chevron_right,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            PopupMenuButton<String>(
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
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForType(String name) {
    switch (name.toLowerCase()) {
      case 'color':
        return Icons.palette_outlined;
      case 'size':
        return Icons.straighten_outlined;
      case 'storage':
        return Icons.storage_outlined;
      case 'material':
        return Icons.texture_outlined;
      default:
        return Icons.tune_outlined;
    }
  }
}

/// Form widget for creating/editing an attribute type
class AttributeTypeForm extends StatefulWidget {
  final AttributeType? type;
  final VoidCallback onSaved;

  const AttributeTypeForm({
    super.key,
    this.type,
    required this.onSaved,
  });

  @override
  State<AttributeTypeForm> createState() => _AttributeTypeFormState();
}

class _AttributeTypeFormState extends State<AttributeTypeForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _displayNameController = TextEditingController();
  bool _isLoading = false;

  bool get isEditing => widget.type != null;

  @override
  void initState() {
    super.initState();
    if (widget.type != null) {
      _nameController.text = widget.type!.name;
      _displayNameController.text = widget.type!.displayName;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final provider = context.read<AttributeProvider>();
      final name = _nameController.text.trim().toLowerCase().replaceAll(' ', '_');
      final displayName = _displayNameController.text.trim();

      dynamic result;
      if (isEditing) {
        result = await provider.updateAttributeType(
          id: widget.type!.id,
          name: name,
          displayName: displayName,
        );
      } else {
        result = await provider.createAttributeType(
          name: name,
          displayName: displayName,
        );
      }

      setState(() => _isLoading = false);

      if (result != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing
                ? 'Attribute type updated!'
                : 'Attribute type "$displayName" created!'),
          ),
        );
        widget.onSaved();
      } else if (mounted && provider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error!),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isEditing ? 'Edit Attribute Type' : 'Add Attribute Type',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _displayNameController,
              decoration: const InputDecoration(
                labelText: 'Display Name *',
                prefixIcon: Icon(Icons.label_outlined),
                hintText: 'e.g., Color, Size, Storage',
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter display name';
                }
                return null;
              },
              onChanged: (value) {
                if (!isEditing) {
                  _nameController.text =
                      value.trim().toLowerCase().replaceAll(' ', '_');
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Internal Name *',
                prefixIcon: Icon(Icons.code_outlined),
                hintText: 'e.g., color, size, storage',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter internal name';
                }
                if (!RegExp(r'^[a-z_]+$').hasMatch(value.trim())) {
                  return 'Only lowercase letters and underscores';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isLoading ? null : _submit,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEditing ? l10n.save : 'Create'),
            ),
          ],
        ),
      ),
    );
  }
}
