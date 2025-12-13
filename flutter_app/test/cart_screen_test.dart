import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_app/models/product.dart';
import 'package:flutter_app/models/cart_item.dart';
import 'package:flutter_app/providers/cart_provider.dart';
import 'package:flutter_app/providers/order_provider.dart';
import 'package:flutter_app/providers/product_provider.dart';

void main() {
  group('Cart Screen Widget Tests', () {
    late CartProvider cartProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      cartProvider = CartProvider();
    });

    Widget createCartWidget(Widget child) {
      return MaterialApp(
        home: Scaffold(
          body: MultiProvider(
            providers: [
              ChangeNotifierProvider<CartProvider>.value(value: cartProvider),
            ],
            child: child,
          ),
        ),
      );
    }

    group('Cart Item Display', () {
      testWidgets('should display cart item name', (tester) async {
        const product = Product(
          id: 1,
          name: 'Test Product',
          price: 19.99,
          stock: 10,
        );
        cartProvider.addToCart(product);

        await tester.pumpWidget(createCartWidget(
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              final item = cart.items.first;
              return Text(item.productName);
            },
          ),
        ));

        expect(find.text('Test Product'), findsOneWidget);
      });

      testWidgets('should display cart item price', (tester) async {
        const product = Product(
          id: 1,
          name: 'Test Product',
          price: 19.99,
          stock: 10,
        );
        cartProvider.addToCart(product);

        await tester.pumpWidget(createCartWidget(
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              final item = cart.items.first;
              return Text('\$${item.price.toStringAsFixed(2)}');
            },
          ),
        ));

        expect(find.text('\$19.99'), findsOneWidget);
      });

      testWidgets('should display cart item quantity', (tester) async {
        const product = Product(
          id: 1,
          name: 'Test Product',
          price: 19.99,
          stock: 10,
        );
        cartProvider.addToCart(product, quantity: 3);

        await tester.pumpWidget(createCartWidget(
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              final item = cart.items.first;
              return Text('${item.quantity}');
            },
          ),
        ));

        expect(find.text('3'), findsOneWidget);
      });

      testWidgets('should display item total', (tester) async {
        const product = Product(
          id: 1,
          name: 'Test Product',
          price: 10.00,
          stock: 10,
        );
        cartProvider.addToCart(product, quantity: 3);

        await tester.pumpWidget(createCartWidget(
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              final item = cart.items.first;
              return Text('\$${item.itemTotal.toStringAsFixed(2)}');
            },
          ),
        ));

        expect(find.text('\$30.00'), findsOneWidget);
      });
    });

    group('Cart Summary', () {
      testWidgets('should display subtotal', (tester) async {
        const product1 = Product(id: 1, name: 'Product 1', price: 10.00, stock: 10);
        const product2 = Product(id: 2, name: 'Product 2', price: 20.00, stock: 10);

        cartProvider.addToCart(product1, quantity: 2);
        cartProvider.addToCart(product2, quantity: 1);

        await tester.pumpWidget(createCartWidget(
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Text('Subtotal: \$${cart.subtotal.toStringAsFixed(2)}');
            },
          ),
        ));

        expect(find.text('Subtotal: \$40.00'), findsOneWidget);
      });

      testWidgets('should display tax amount', (tester) async {
        const product = Product(id: 1, name: 'Product', price: 100.00, stock: 10);

        cartProvider.addToCart(product);
        cartProvider.setTaxRate(0.10);

        await tester.pumpWidget(createCartWidget(
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Text('Tax: \$${cart.taxAmount.toStringAsFixed(2)}');
            },
          ),
        ));

        expect(find.text('Tax: \$10.00'), findsOneWidget);
      });

      testWidgets('should display total', (tester) async {
        const product = Product(id: 1, name: 'Product', price: 100.00, stock: 10);

        cartProvider.addToCart(product);
        cartProvider.setTaxRate(0.10);

        await tester.pumpWidget(createCartWidget(
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Text('Total: \$${cart.total.toStringAsFixed(2)}');
            },
          ),
        ));

        expect(find.text('Total: \$110.00'), findsOneWidget);
      });

      testWidgets('should display item count', (tester) async {
        const product1 = Product(id: 1, name: 'Product 1', price: 10.00, stock: 10);
        const product2 = Product(id: 2, name: 'Product 2', price: 20.00, stock: 10);

        cartProvider.addToCart(product1, quantity: 3);
        cartProvider.addToCart(product2, quantity: 2);

        await tester.pumpWidget(createCartWidget(
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Text('Items: ${cart.itemCount}');
            },
          ),
        ));

        expect(find.text('Items: 5'), findsOneWidget);
      });
    });

    group('Cart Interactions', () {
      testWidgets('should update quantity on increment', (tester) async {
        const product = Product(
          id: 1,
          name: 'Test Product',
          price: 19.99,
          stock: 10,
        );
        cartProvider.addToCart(product);

        await tester.pumpWidget(createCartWidget(
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Column(
                children: [
                  Text('Qty: ${cart.items.first.quantity}'),
                  ElevatedButton(
                    onPressed: () => cart.incrementQuantity(1),
                    child: const Text('Increment'),
                  ),
                ],
              );
            },
          ),
        ));

        expect(find.text('Qty: 1'), findsOneWidget);

        await tester.tap(find.text('Increment'));
        await tester.pump();

        expect(find.text('Qty: 2'), findsOneWidget);
      });

      testWidgets('should update quantity on decrement', (tester) async {
        const product = Product(
          id: 1,
          name: 'Test Product',
          price: 19.99,
          stock: 10,
        );
        cartProvider.addToCart(product, quantity: 3);

        await tester.pumpWidget(createCartWidget(
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Column(
                children: [
                  Text('Qty: ${cart.items.first.quantity}'),
                  ElevatedButton(
                    onPressed: () => cart.decrementQuantity(1),
                    child: const Text('Decrement'),
                  ),
                ],
              );
            },
          ),
        ));

        expect(find.text('Qty: 3'), findsOneWidget);

        await tester.tap(find.text('Decrement'));
        await tester.pump();

        expect(find.text('Qty: 2'), findsOneWidget);
      });

      testWidgets('should remove item from cart', (tester) async {
        const product = Product(
          id: 1,
          name: 'Test Product',
          price: 19.99,
          stock: 10,
        );
        cartProvider.addToCart(product);

        await tester.pumpWidget(createCartWidget(
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Column(
                children: [
                  Text('Items: ${cart.items.length}'),
                  ElevatedButton(
                    onPressed: () => cart.removeFromCart(1),
                    child: const Text('Remove'),
                  ),
                ],
              );
            },
          ),
        ));

        expect(find.text('Items: 1'), findsOneWidget);

        await tester.tap(find.text('Remove'));
        await tester.pump();

        expect(find.text('Items: 0'), findsOneWidget);
      });

      testWidgets('should clear all items', (tester) async {
        const product1 = Product(id: 1, name: 'Product 1', price: 10.00, stock: 10);
        const product2 = Product(id: 2, name: 'Product 2', price: 20.00, stock: 10);

        cartProvider.addToCart(product1);
        cartProvider.addToCart(product2);

        await tester.pumpWidget(createCartWidget(
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Column(
                children: [
                  Text('Items: ${cart.items.length}'),
                  ElevatedButton(
                    onPressed: () => cart.clearCart(),
                    child: const Text('Clear'),
                  ),
                ],
              );
            },
          ),
        ));

        expect(find.text('Items: 2'), findsOneWidget);

        await tester.tap(find.text('Clear'));
        await tester.pump();

        expect(find.text('Items: 0'), findsOneWidget);
      });
    });

    group('Empty Cart State', () {
      testWidgets('should show empty state when cart is empty', (tester) async {
        await tester.pumpWidget(createCartWidget(
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              if (cart.isEmpty) {
                return const Text('Your cart is empty');
              }
              return const Text('Cart has items');
            },
          ),
        ));

        expect(find.text('Your cart is empty'), findsOneWidget);
      });

      testWidgets('should not show empty state when cart has items', (tester) async {
        const product = Product(id: 1, name: 'Product', price: 10.00, stock: 10);
        cartProvider.addToCart(product);

        await tester.pumpWidget(createCartWidget(
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              if (cart.isEmpty) {
                return const Text('Your cart is empty');
              }
              return const Text('Cart has items');
            },
          ),
        ));

        expect(find.text('Cart has items'), findsOneWidget);
      });
    });
  });

  group('Order Model Tests', () {
    test('should calculate order item total', () {
      const item = CartItem(
        productId: 1,
        productName: 'Test',
        price: 25.00,
        quantity: 4,
        availableStock: 10,
      );

      expect(item.itemTotal, 100.00);
    });

    test('should create cart item with copy', () {
      const original = CartItem(
        productId: 1,
        productName: 'Test',
        price: 25.00,
        quantity: 2,
        availableStock: 10,
      );

      final updated = original.copyWith(quantity: 5);

      expect(updated.quantity, 5);
      expect(updated.productId, 1);
      expect(updated.productName, 'Test');
      expect(updated.price, 25.00);
    });
  });
}
