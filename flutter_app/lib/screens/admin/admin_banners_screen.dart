import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../models/banner.dart' as models;
import 'banners/banners.dart';

class AdminBannersScreen extends StatefulWidget {
  const AdminBannersScreen({super.key});

  @override
  State<AdminBannersScreen> createState() => _AdminBannersScreenState();
}

class _AdminBannersScreenState extends State<AdminBannersScreen> {
  bool _showAddForm = false;
  models.Banner? _editingBanner;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadAllBanners();
    });
  }

  void _startEditing(models.Banner banner) {
    setState(() {
      _editingBanner = banner;
      _showAddForm = true;
    });
  }

  void _cancelEditing() {
    setState(() {
      _editingBanner = null;
      _showAddForm = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Banners'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_showAddForm ? Icons.list : Icons.add),
            onPressed: () {
              setState(() {
                _showAddForm = !_showAddForm;
                if (!_showAddForm) _editingBanner = null;
              });
            },
            tooltip: _showAddForm ? 'View Banners' : 'Add Banner',
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _showAddForm
            ? BannerForm(
                banner: _editingBanner,
                onCancel: _cancelEditing,
                onSaved: _cancelEditing,
              )
            : BannerList(onEdit: _startEditing),
      ),
    );
  }
}
