import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_app/models/product.dart';
import 'package:flutter_app/providers/cart_provider.dart';
import 'package:flutter_app/widgets/product_card.dart';

void main() {
  group('ProductCard Widget Tests', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
    });

    Widget createProductCard(Product product, {VoidCallback? onTap}) {
      return MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 300,
            width: 200,
            child: ProductCard(
              product: product,
              onTap: onTap,
            ),
          ),
        ),
      );
    }

    testWidgets('should display product name', (tester) async {
      const product = Product(
        id: 1,
        name: 'Test Product',
        price: 19.99,
        stock: 10,
      );

      await tester.pumpWidget(createProductCard(product));

      expect(find.text('Test Product'), findsOneWidget);
    });

    testWidgets('should display product price', (tester) async {
      const product = Product(
        id: 1,
        name: 'Test Product',
        price: 19.99,
        stock: 10,
      );

      await tester.pumpWidget(createProductCard(product));

      expect(find.text('\$19.99'), findsOneWidget);
    });

    testWidgets('should show out of stock badge when stock is 0', (tester) async {
      const product = Product(
        id: 1,
        name: 'Out of Stock Product',
        price: 19.99,
        stock: 0,
      );

      await tester.pumpWidget(createProductCard(product));

      expect(find.text('Out of Stock'), findsOneWidget);
    });

    testWidgets('should not show out of stock badge when in stock', (tester) async {
      const product = Product(
        id: 1,
        name: 'In Stock Product',
        price: 19.99,
        stock: 10,
      );

      await tester.pumpWidget(createProductCard(product));

      expect(find.text('Out of Stock'), findsNothing);
    });

    testWidgets('should show low stock badge when stock < 5', (tester) async {
      const product = Product(
        id: 1,
        name: 'Low Stock Product',
        price: 19.99,
        stock: 3,
      );

      await tester.pumpWidget(createProductCard(product));

      expect(find.text('Low Stock'), findsOneWidget);
    });

    testWidgets('should not show low stock badge when stock >= 5', (tester) async {
      const product = Product(
        id: 1,
        name: 'Normal Stock Product',
        price: 19.99,
        stock: 10,
      );

      await tester.pumpWidget(createProductCard(product));

      expect(find.text('Low Stock'), findsNothing);
    });

    testWidgets('should call onTap callback when tapped', (tester) async {
      bool tapped = false;
      const product = Product(
        id: 1,
        name: 'Test Product',
        price: 19.99,
        stock: 10,
      );

      await tester.pumpWidget(createProductCard(product, onTap: () {
        tapped = true;
      }));

      await tester.tap(find.byType(ProductCard));
      await tester.pump();

      expect(tapped, true);
    });

    testWidgets('should show placeholder icon when no image', (tester) async {
      const product = Product(
        id: 1,
        name: 'No Image Product',
        price: 19.99,
        stock: 10,
      );

      await tester.pumpWidget(createProductCard(product));

      expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
    });
  });

  group('Product Model Tests', () {
    test('should identify out of stock products', () {
      const outOfStock = Product(id: 1, name: 'Test', price: 10.0, stock: 0);
      const inStock = Product(id: 2, name: 'Test 2', price: 10.0, stock: 5);

      expect(outOfStock.isOutOfStock, true);
      expect(inStock.isOutOfStock, false);
    });

    test('should identify low stock products', () {
      const lowStock = Product(id: 1, name: 'Test', price: 10.0, stock: 3);
      const normalStock = Product(id: 2, name: 'Test 2', price: 10.0, stock: 10);

      expect(lowStock.isLowStock, true);
      expect(normalStock.isLowStock, false);
    });

    test('should create from JSON', () {
      final json = {
        'id': 1,
        'name': 'JSON Product',
        'price': 29.99,
        'stock': 15,
        'description': 'A test product',
        'imageUrl': 'https://example.com/image.jpg',
      };

      final product = Product.fromJson(json);

      expect(product.id, 1);
      expect(product.name, 'JSON Product');
      expect(product.price, 29.99);
      expect(product.stock, 15);
      expect(product.description, 'A test product');
      expect(product.imageUrl, 'https://example.com/image.jpg');
    });

    test('should convert to JSON', () {
      const product = Product(
        id: 1,
        name: 'Test Product',
        price: 19.99,
        stock: 10,
        description: 'Description',
      );

      final json = product.toJson();

      expect(json['name'], 'Test Product');
      expect(json['price'], 19.99);
      expect(json['stock'], 10);
      expect(json['description'], 'Description');
    });

    test('should handle null description and imageUrl', () {
      final json = {
        'id': 1,
        'name': 'Simple Product',
        'price': 9.99,
        'stock': 5,
      };

      final product = Product.fromJson(json);

      expect(product.description, null);
      expect(product.imageUrl, null);
    });
  });

  group('CartProvider Integration Tests', () {
    late CartProvider cartProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      cartProvider = CartProvider();
    });

    test('should add product to cart', () {
      const product = Product(id: 1, name: 'Test', price: 10.0, stock: 5);

      cartProvider.addToCart(product);

      expect(cartProvider.items.length, 1);
      expect(cartProvider.items.first.productId, 1);
    });

    test('should track cart quantity for products', () {
      const product = Product(id: 1, name: 'Test', price: 10.0, stock: 10);

      expect(cartProvider.getQuantityInCart(1), 0);

      cartProvider.addToCart(product, quantity: 3);

      expect(cartProvider.getQuantityInCart(1), 3);
    });

    test('should check if can add more to cart', () {
      const product = Product(id: 1, name: 'Test', price: 10.0, stock: 5);

      expect(cartProvider.canAddToCart(product), true);

      cartProvider.addToCart(product, quantity: 5);

      expect(cartProvider.canAddToCart(product), false);
    });

    test('should properly calculate totals with multiple products', () {
      const product1 = Product(id: 1, name: 'Product 1', price: 10.00, stock: 10);
      const product2 = Product(id: 2, name: 'Product 2', price: 25.50, stock: 10);

      cartProvider.addToCart(product1, quantity: 2); // 20.00
      cartProvider.addToCart(product2, quantity: 3); // 76.50
      cartProvider.setTaxRate(0.08); // 8% tax

      expect(cartProvider.subtotal, 96.50);
      expect(cartProvider.taxAmount, 7.72); // 96.50 * 0.08 = 7.72
      expect(cartProvider.total, 104.22);
    });
  });
}
