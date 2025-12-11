import 'dart:async';
import 'package:flutter/material.dart';

/// A selectable item with common properties
class SelectableItem {
  final String id;
  final String name;
  final String? subtitle;
  final String? imageUrl;

  const SelectableItem({
    required this.id,
    required this.name,
    this.subtitle,
    this.imageUrl,
  });
}

/// Callback for loading data with search and pagination
typedef EntityLoader = Future<List<SelectableItem>> Function({
  String? search,
  required int page,
  required int pageSize,
});

/// A reusable bottom sheet for selecting entities (products, categories, brands, etc.)
/// with search and pagination support
class EntitySelectionSheet extends StatefulWidget {
  final String title;
  final EntityLoader loader;
  final String? selectedId;
  final void Function(SelectableItem) onSelected;
  final IconData placeholderIcon;
  final int pageSize;

  const EntitySelectionSheet({
    super.key,
    required this.title,
    required this.loader,
    required this.onSelected,
    this.selectedId,
    this.placeholderIcon = Icons.image_outlined,
    this.pageSize = 20,
  });

  /// Shows the selection sheet as a modal bottom sheet
  static Future<SelectableItem?> show({
    required BuildContext context,
    required String title,
    required EntityLoader loader,
    String? selectedId,
    IconData placeholderIcon = Icons.image_outlined,
    int pageSize = 20,
  }) async {
    SelectableItem? result;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => EntitySelectionSheet(
          title: title,
          loader: loader,
          selectedId: selectedId,
          placeholderIcon: placeholderIcon,
          pageSize: pageSize,
          onSelected: (item) {
            result = item;
            Navigator.pop(context);
          },
        ),
      ),
    );

    return result;
  }

  @override
  State<EntitySelectionSheet> createState() => _EntitySelectionSheetState();
}

class _EntitySelectionSheetState extends State<EntitySelectionSheet> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final List<SelectableItem> _items = [];

  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 0;
  String _lastSearch = '';
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _loadMore();
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (_lastSearch != _searchController.text) {
        _lastSearch = _searchController.text;
        _resetAndLoad();
      }
    });
  }

  void _resetAndLoad() {
    setState(() {
      _items.clear();
      _currentPage = 0;
      _hasMore = true;
    });
    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);

    try {
      final search = _searchController.text.trim();
      final newItems = await widget.loader(
        search: search.isEmpty ? null : search,
        page: _currentPage,
        pageSize: widget.pageSize,
      );

      if (mounted) {
        setState(() {
          _items.addAll(newItems);
          _currentPage++;
          _hasMore = newItems.length >= widget.pageSize;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      debugPrint('Error loading items: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        children: [
          // Handle bar
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header with title and search
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ],
            ),
          ),

          // List
          Expanded(
            child: _buildList(),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_items.isEmpty && _isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_items.isEmpty && !_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              widget.placeholderIcon,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              'No items found',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: _items.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _items.length) {
          return _isLoading
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                )
              : const SizedBox.shrink();
        }

        final item = _items[index];
        final isSelected = item.id == widget.selectedId;

        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: item.imageUrl != null
                ? Image.network(
                    item.imageUrl!,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildPlaceholder(),
                  )
                : _buildPlaceholder(),
          ),
          title: Text(
            item.name,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          subtitle: item.subtitle != null
              ? Text(
                  item.subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : null,
          trailing: isSelected
              ? Icon(
                  Icons.check_circle,
                  color: Theme.of(context).colorScheme.primary,
                )
              : null,
          selected: isSelected,
          onTap: () => widget.onSelected(item),
        );
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 48,
      height: 48,
      color: Colors.grey[200],
      child: Icon(widget.placeholderIcon),
    );
  }
}
