import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/models/product.dart';
import 'package:flutter_app/models/cart_item.dart';
import 'package:flutter_app/providers/cart_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('CartProvider Tests', () {
    late CartProvider cartProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      cartProvider = CartProvider();
    });

    group('Adding items to cart', () {
      test('should add a product to empty cart', () {
        final product = const Product(
          id: 1,
          name: 'Test Product',
          price: 19.99,
          stock: 10,
        );

        cartProvider.addToCart(product);

        expect(cartProvider.items.length, 1);
        expect(cartProvider.items.first.productId, 1);
        expect(cartProvider.items.first.quantity, 1);
      });

      test('should increment quantity when adding same product', () {
        final product = const Product(
          id: 1,
          name: 'Test Product',
          price: 19.99,
          stock: 10,
        );

        cartProvider.addToCart(product);
        cartProvider.addToCart(product);

        expect(cartProvider.items.length, 1);
        expect(cartProvider.items.first.quantity, 2);
      });

      test('should add multiple different products', () {
        final product1 = const Product(
          id: 1,
          name: 'Product 1',
          price: 19.99,
          stock: 10,
        );
        final product2 = const Product(
          id: 2,
          name: 'Product 2',
          price: 29.99,
          stock: 5,
        );

        cartProvider.addToCart(product1);
        cartProvider.addToCart(product2);

        expect(cartProvider.items.length, 2);
      });

      test('should not add out of stock product', () {
        final product = const Product(
          id: 1,
          name: 'Out of Stock',
          price: 19.99,
          stock: 0,
        );

        cartProvider.addToCart(product);

        expect(cartProvider.items.length, 0);
      });

      test('should not exceed available stock', () {
        final product = const Product(
          id: 1,
          name: 'Limited Stock',
          price: 19.99,
          stock: 3,
        );

        cartProvider.addToCart(product, quantity: 5);

        expect(cartProvider.items.first.quantity, 3);
      });
    });

    group('Removing items from cart', () {
      test('should remove item from cart', () {
        final product = const Product(
          id: 1,
          name: 'Test Product',
          price: 19.99,
          stock: 10,
        );

        cartProvider.addToCart(product);
        cartProvider.removeFromCart(1);

        expect(cartProvider.items.length, 0);
      });

      test('should clear all items', () {
        final product1 = const Product(id: 1, name: 'Product 1', price: 19.99, stock: 10);
        final product2 = const Product(id: 2, name: 'Product 2', price: 29.99, stock: 5);

        cartProvider.addToCart(product1);
        cartProvider.addToCart(product2);
        cartProvider.clearCart();

        expect(cartProvider.items.length, 0);
        expect(cartProvider.isEmpty, true);
      });
    });

    group('Updating quantity', () {
      test('should update quantity correctly', () {
        final product = const Product(
          id: 1,
          name: 'Test Product',
          price: 19.99,
          stock: 10,
        );

        cartProvider.addToCart(product);
        cartProvider.updateQuantity(1, 5);

        expect(cartProvider.items.first.quantity, 5);
      });

      test('should increment quantity', () {
        final product = const Product(
          id: 1,
          name: 'Test Product',
          price: 19.99,
          stock: 10,
        );

        cartProvider.addToCart(product);
        cartProvider.incrementQuantity(1);

        expect(cartProvider.items.first.quantity, 2);
      });

      test('should decrement quantity', () {
        final product = const Product(
          id: 1,
          name: 'Test Product',
          price: 19.99,
          stock: 10,
        );

        cartProvider.addToCart(product, quantity: 3);
        cartProvider.decrementQuantity(1);

        expect(cartProvider.items.first.quantity, 2);
      });

      test('should remove item when decrementing to zero', () {
        final product = const Product(
          id: 1,
          name: 'Test Product',
          price: 19.99,
          stock: 10,
        );

        cartProvider.addToCart(product);
        cartProvider.decrementQuantity(1);

        expect(cartProvider.items.length, 0);
      });

      test('should remove item when updating to zero', () {
        final product = const Product(
          id: 1,
          name: 'Test Product',
          price: 19.99,
          stock: 10,
        );

        cartProvider.addToCart(product);
        cartProvider.updateQuantity(1, 0);

        expect(cartProvider.items.length, 0);
      });
    });

    group('Cart calculations', () {
      test('should calculate subtotal correctly', () {
        final product1 = const Product(id: 1, name: 'Product 1', price: 10.00, stock: 10);
        final product2 = const Product(id: 2, name: 'Product 2', price: 20.00, stock: 10);

        cartProvider.addToCart(product1, quantity: 2); // 20.00
        cartProvider.addToCart(product2, quantity: 1); // 20.00

        expect(cartProvider.subtotal, 40.00);
      });

      test('should calculate tax amount correctly', () {
        final product = const Product(id: 1, name: 'Product', price: 100.00, stock: 10);

        cartProvider.addToCart(product);
        cartProvider.setTaxRate(0.10); // 10% tax

        expect(cartProvider.taxAmount, 10.00);
      });

      test('should calculate total correctly', () {
        final product = const Product(id: 1, name: 'Product', price: 100.00, stock: 10);

        cartProvider.addToCart(product);
        cartProvider.setTaxRate(0.10); // 10% tax

        expect(cartProvider.total, 110.00);
      });

      test('should round tax amount to 2 decimal places', () {
        final product = const Product(id: 1, name: 'Product', price: 33.33, stock: 10);

        cartProvider.addToCart(product);
        cartProvider.setTaxRate(0.07); // 7% tax

        // 33.33 * 0.07 = 2.3331, should round to 2.33
        expect(cartProvider.taxAmount, 2.33);
      });

      test('should count total items in cart', () {
        final product1 = const Product(id: 1, name: 'Product 1', price: 10.00, stock: 10);
        final product2 = const Product(id: 2, name: 'Product 2', price: 20.00, stock: 10);

        cartProvider.addToCart(product1, quantity: 3);
        cartProvider.addToCart(product2, quantity: 2);

        expect(cartProvider.itemCount, 5);
      });

      test('should return zero for empty cart', () {
        expect(cartProvider.subtotal, 0.0);
        expect(cartProvider.taxAmount, 0.0);
        expect(cartProvider.total, 0.0);
        expect(cartProvider.itemCount, 0);
      });
    });

    group('Cart state', () {
      test('should report empty state correctly', () {
        expect(cartProvider.isEmpty, true);

        final product = const Product(id: 1, name: 'Product', price: 10.00, stock: 10);
        cartProvider.addToCart(product);

        expect(cartProvider.isEmpty, false);
      });

      test('should get quantity in cart for product', () {
        final product = const Product(id: 1, name: 'Product', price: 10.00, stock: 10);

        expect(cartProvider.getQuantityInCart(1), 0);

        cartProvider.addToCart(product, quantity: 3);

        expect(cartProvider.getQuantityInCart(1), 3);
      });

      test('should check if can add to cart', () {
        final product = const Product(id: 1, name: 'Product', price: 10.00, stock: 5);

        expect(cartProvider.canAddToCart(product), true);

        cartProvider.addToCart(product, quantity: 5);

        expect(cartProvider.canAddToCart(product), false);
      });
    });
  });

  group('CartItem Tests', () {
    test('should calculate item total correctly', () {
      const item = CartItem(
        productId: 1,
        productName: 'Test',
        price: 25.50,
        quantity: 3,
        availableStock: 10,
      );

      expect(item.itemTotal, 76.50);
    });

    test('should create from product correctly', () {
      const product = Product(
        id: 1,
        name: 'Test Product',
        price: 19.99,
        stock: 10,
        imageUrl: 'https://example.com/image.jpg',
      );

      final item = CartItem.fromProduct(product, 2);

      expect(item.productId, 1);
      expect(item.productName, 'Test Product');
      expect(item.price, 19.99);
      expect(item.quantity, 2);
      expect(item.availableStock, 10);
      expect(item.imageUrl, 'https://example.com/image.jpg');
    });

    test('should convert to order item correctly', () {
      const item = CartItem(
        productId: 5,
        productName: 'Test',
        price: 25.50,
        quantity: 3,
        availableStock: 10,
      );

      final orderItem = item.toOrderItem();

      expect(orderItem['productId'], 5);
      expect(orderItem['quantity'], 3);
    });
  });
}
