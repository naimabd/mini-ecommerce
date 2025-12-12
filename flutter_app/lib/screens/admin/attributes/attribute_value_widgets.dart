import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../providers/attribute_provider.dart';
import '../../../models/attribute_type.dart';
import '../../../models/attribute_value.dart';

/// List widget displaying all values for an attribute type
class AttributeValuesList extends StatelessWidget {
  final AttributeType type;
  final VoidCallback onBack;

  const AttributeValuesList({
    super.key,
    required this.type,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AttributeProvider>(
      builder: (context, provider, child) {
        final values = provider.getValuesForType(type.id);

        if (values.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.list_alt_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text('No values for ${type.displayName}'),
                const SizedBox(height: 8),
                Text(
                  type.name == 'color'
                      ? 'Add values like Red, Blue, Green...'
                      : type.name == 'size'
                          ? 'Add values like S, M, L, XL...'
                          : 'Add values for this attribute',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadValuesForType(type.id, refresh: true),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: values.length,
            itemBuilder: (context, index) {
              final value = values[index];
              return AttributeValueCard(
                value: value,
                onEdit: () => _showEditValueDialog(context, value),
                onDelete: () => _confirmDeleteValue(context, provider, value),
              );
            },
          ),
        );
      },
    );
  }

  void _showEditValueDialog(BuildContext context, AttributeValue value) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => AttributeValueForm(
        typeId: type.id,
        value: value,
        onSaved: () => Navigator.pop(ctx),
      ),
    );
  }

  void _confirmDeleteValue(
      BuildContext context, AttributeProvider provider, AttributeValue value) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete),
        content: Text('Are you sure you want to delete "${value.displayValue}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final success =
                  await provider.deleteAttributeValue(value.id, type.id);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Value deleted')),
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

/// Card widget for displaying an attribute value
class AttributeValueCard extends StatelessWidget {
  final AttributeValue value;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AttributeValueCard({
    super.key,
    required this.value,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: value.isColorAttribute
            ? Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: value.color,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                    width: 1,
                  ),
                ),
              )
            : Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    value.value.substring(0, value.value.length > 2 ? 2 : value.value.length).toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
        title: Text(
          value.displayValue,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          'Value: ${value.value}${value.colorCode != null ? ' | ${value.colorCode}' : ''}',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'edit') onEdit();
            if (v == 'delete') onDelete();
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

/// Form widget for creating/editing an attribute value
class AttributeValueForm extends StatefulWidget {
  final int typeId;
  final AttributeValue? value;
  final VoidCallback onSaved;

  const AttributeValueForm({
    super.key,
    required this.typeId,
    this.value,
    required this.onSaved,
  });

  @override
  State<AttributeValueForm> createState() => _AttributeValueFormState();
}

class _AttributeValueFormState extends State<AttributeValueForm> {
  final _formKey = GlobalKey<FormState>();
  final _valueController = TextEditingController();
  final _displayValueController = TextEditingController();
  final _colorCodeController = TextEditingController();
  bool _isLoading = false;
  Color? _selectedColor;

  bool get isEditing => widget.value != null;

  @override
  void initState() {
    super.initState();
    if (widget.value != null) {
      _valueController.text = widget.value!.value;
      _displayValueController.text = widget.value!.displayValue;
      _colorCodeController.text = widget.value!.colorCode ?? '';
      _selectedColor = widget.value!.color;
    }
  }

  @override
  void dispose() {
    _valueController.dispose();
    _displayValueController.dispose();
    _colorCodeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final provider = context.read<AttributeProvider>();
      final value = _valueController.text.trim();
      final displayValue = _displayValueController.text.trim();
      final colorCode = _colorCodeController.text.trim().isEmpty
          ? null
          : _colorCodeController.text.trim();

      dynamic result;
      if (isEditing) {
        result = await provider.updateAttributeValue(
          id: widget.value!.id,
          attributeTypeId: widget.typeId,
          value: value,
          displayValue: displayValue,
          colorCode: colorCode,
        );
      } else {
        result = await provider.createAttributeValue(
          attributeTypeId: widget.typeId,
          value: value,
          displayValue: displayValue,
          colorCode: colorCode,
        );
      }

      setState(() => _isLoading = false);

      if (result != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing
                ? 'Value updated!'
                : 'Value "$displayValue" added!'),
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

  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Color'),
        content: SingleChildScrollView(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Colors.red,
              Colors.pink,
              Colors.purple,
              Colors.deepPurple,
              Colors.indigo,
              Colors.blue,
              Colors.lightBlue,
              Colors.cyan,
              Colors.teal,
              Colors.green,
              Colors.lightGreen,
              Colors.lime,
              Colors.yellow,
              Colors.amber,
              Colors.orange,
              Colors.deepOrange,
              Colors.brown,
              Colors.grey,
              Colors.blueGrey,
              Colors.black,
              Colors.white,
            ].map((color) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedColor = color;
                    _colorCodeController.text =
                        '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
                  });
                  Navigator.pop(context);
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: color == _selectedColor
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey,
                      width: color == _selectedColor ? 3 : 1,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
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
                  isEditing ? 'Edit Value' : 'Add Value',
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
              controller: _displayValueController,
              decoration: const InputDecoration(
                labelText: 'Display Value *',
                prefixIcon: Icon(Icons.label_outlined),
                hintText: 'e.g., Red, Large, 128GB',
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter display value';
                }
                return null;
              },
              onChanged: (value) {
                if (!isEditing) {
                  _valueController.text =
                      value.trim().toLowerCase().replaceAll(' ', '_');
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _valueController,
              decoration: const InputDecoration(
                labelText: 'Internal Value *',
                prefixIcon: Icon(Icons.code_outlined),
                hintText: 'e.g., red, large, 128gb',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter internal value';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _colorCodeController,
                    decoration: InputDecoration(
                      labelText: 'Color Code (optional)',
                      prefixIcon: const Icon(Icons.palette_outlined),
                      hintText: '#FF0000',
                      suffixIcon: _selectedColor != null
                          ? Container(
                              margin: const EdgeInsets.all(8),
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: _selectedColor,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.grey),
                              ),
                            )
                          : null,
                    ),
                    onChanged: (value) {
                      if (value.isNotEmpty && value.startsWith('#')) {
                        try {
                          String hex = value.replaceFirst('#', '');
                          if (hex.length == 6) {
                            setState(() {
                              _selectedColor =
                                  Color(int.parse('FF$hex', radix: 16));
                            });
                          }
                        } catch (_) {}
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _showColorPicker,
                  icon: const Icon(Icons.colorize),
                  tooltip: 'Pick color',
                ),
              ],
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
                  : Text(isEditing ? l10n.save : 'Add Value'),
            ),
          ],
        ),
      ),
    );
  }
}
