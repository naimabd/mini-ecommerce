import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/attribute_provider.dart';
import '../../models/attribute_type.dart';
import 'attributes/attributes.dart';

class AdminAttributesScreen extends StatefulWidget {
  const AdminAttributesScreen({super.key});

  @override
  State<AdminAttributesScreen> createState() => _AdminAttributesScreenState();
}

class _AdminAttributesScreenState extends State<AdminAttributesScreen> {
  AttributeType? _selectedType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttributeProvider>().loadAttributeTypes(refresh: true);
    });
  }

  void _selectType(AttributeType type) {
    setState(() => _selectedType = type);
    context.read<AttributeProvider>().loadValuesForType(type.id);
  }

  void _clearSelection() {
    setState(() => _selectedType = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedType?.displayName ?? 'Attributes'),
        centerTitle: true,
        leading: _selectedType != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _clearSelection,
              )
            : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _selectedType != null
                ? _showAddValueDialog()
                : _showAddTypeDialog(),
            tooltip: _selectedType != null ? 'Add Value' : 'Add Attribute Type',
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _selectedType == null
            ? AttributeTypesList(onSelect: _selectType)
            : AttributeValuesList(
                type: _selectedType!,
                onBack: _clearSelection,
              ),
      ),
    );
  }

  void _showAddTypeDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AttributeTypeForm(
        onSaved: () => Navigator.pop(context),
      ),
    );
  }

  void _showAddValueDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AttributeValueForm(
        typeId: _selectedType!.id,
        onSaved: () => Navigator.pop(context),
      ),
    );
  }
}
