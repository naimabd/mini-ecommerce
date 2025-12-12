import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers/product_provider.dart';
import '../../models/product.dart';

class AdminLowStockScreen extends StatefulWidget {
  const AdminLowStockScreen({super.key});

  @override
  State<AdminLowStockScreen> createState() => _AdminLowStockScreenState();
}

class _AdminLowStockScreenState extends State<AdminLowStockScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadLowStockProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.lowStockAlerts),
        centerTitle: true,
      ),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, child) {
          if (productProvider.lowStockProducts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 80,
                    color: Colors.green.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.allProductsWellStocked,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.noLowStockItems,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            );
          }

          final outOfStock = productProvider.lowStockProducts
              .where((p) => p.isOutOfStock)
              .toList();
          final lowStock = productProvider.lowStockProducts
              .where((p) => !p.isOutOfStock)
              .toList();

          return RefreshIndicator(
            onRefresh: () async => productProvider.loadLowStockProducts(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Summary Card
                _SummaryCard(
                  outOfStockCount: outOfStock.length,
                  lowStockCount: lowStock.length,
                ),
                const SizedBox(height: 24),

                // Out of Stock Section
                if (outOfStock.isNotEmpty) ...[
                  _SectionHeader(
                    title: l10n.outOfStock,
                    count: outOfStock.length,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 8),
                  ...outOfStock.map((p) => _LowStockCard(product: p)),
                  const SizedBox(height: 24),
                ],

                // Low Stock Section
                if (lowStock.isNotEmpty) ...[
                  _SectionHeader(
                    title: l10n.lowStock,
                    count: lowStock.length,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 8),
                  ...lowStock.map((p) => _LowStockCard(product: p)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int outOfStockCount;
  final int lowStockCount;

  const _SummaryCard({
    required this.outOfStockCount,
    required this.lowStockCount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      color: Theme.of(context).colorScheme.errorContainer.withOpacity(0.3),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                color: Colors.red.shade700,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.stockAlertSummary,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$outOfStockCount ${l10n.outOfStock}, $lowStockCount ${l10n.lowStock}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _LowStockCard extends StatelessWidget {
  final Product product;

  const _LowStockCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: product.isOutOfStock
                ? Colors.red.shade50
                : Colors.orange.shade50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            product.isOutOfStock ? Icons.error_outline : Icons.warning_outlined,
            color: product.isOutOfStock ? Colors.red : Colors.orange,
          ),
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: product.isOutOfStock ? Colors.red.shade100 : Colors.orange.shade100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            product.isOutOfStock ? l10n.outOfStock : l10n.stockLeft(product.stock),
            style: TextStyle(
              color: product.isOutOfStock ? Colors.red.shade800 : Colors.orange.shade800,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
