import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/main/main_shell.dart';
import '../screens/admin/admin_shell.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/admin_products_screen.dart';
import '../screens/admin/admin_low_stock_screen.dart';
import '../screens/admin/admin_settings_screen.dart';
import '../screens/admin/admin_categories_screen.dart';
import '../screens/admin/admin_brands_screen.dart';
import '../screens/admin/admin_attributes_screen.dart';
import '../screens/admin/admin_banners_screen.dart';
import '../screens/admin/admin_quick_actions_screen.dart';
import '../screens/admin/admin_orders_screen.dart';
import '../screens/admin/admin_order_details_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/categories/categories_screen.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/wishlist/wishlist_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/catalog/product_details_screen.dart';
import '../screens/orders/orders_screen.dart';
import '../screens/checkout/checkout_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter router(AuthProvider authProvider) {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/',
      refreshListenable: authProvider,
      redirect: (context, state) {
        final isAuthenticated = authProvider.isAuthenticated;
        final isAdmin = authProvider.isAdmin;
        final isAuthRoute = state.matchedLocation == '/login' ||
            state.matchedLocation == '/register';
        final isAdminRoute = state.matchedLocation.startsWith('/admin');
        final isUserRoute = !isAdminRoute && !isAuthRoute;

        // If authenticated and on auth routes, redirect based on role
        if (isAuthenticated && isAuthRoute) {
          return isAdmin ? '/admin' : '/';
        }

        // If admin trying to access user routes (except product details)
        if (isAuthenticated && isAdmin && isUserRoute &&
            !state.matchedLocation.startsWith('/product')) {
          return '/admin';
        }

        // If user trying to access admin routes
        if (isAuthenticated && !isAdmin && isAdminRoute) {
          return '/';
        }

        // If not authenticated and trying to access admin routes
        if (!isAuthenticated && isAdminRoute) {
          return '/login?redirect=${state.matchedLocation}';
        }

        return null;
      },
      routes: [
        // Auth routes (outside shell - no bottom nav)
        GoRoute(
          path: '/login',
          name: 'login',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          name: 'register',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const RegisterScreen(),
        ),

        // Product details (outside shell - full screen, accessible by both)
        GoRoute(
          path: '/product/:id',
          name: 'product',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return ProductDetailsScreen(productId: id);
          },
        ),

        // Checkout route (outside shell - full screen checkout flow)
        GoRoute(
          path: '/checkout',
          name: 'checkout',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const CheckoutScreen(),
        ),

        // Admin Categories (outside shell - full screen)
        GoRoute(
          path: '/admin/categories',
          name: 'admin-categories',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const AdminCategoriesScreen(),
        ),

        // Admin Brands (outside shell - full screen)
        GoRoute(
          path: '/admin/brands',
          name: 'admin-brands',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const AdminBrandsScreen(),
        ),

        // Admin Attributes (outside shell - full screen)
        GoRoute(
          path: '/admin/attributes',
          name: 'admin-attributes',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const AdminAttributesScreen(),
        ),

        // Admin Banners (outside shell - full screen)
        GoRoute(
          path: '/admin/banners',
          name: 'admin-banners',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const AdminBannersScreen(),
        ),

        // Admin Products (outside shell - full screen, accessed from Quick Actions)
        GoRoute(
          path: '/admin/products',
          name: 'admin-products',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const AdminProductsScreen(),
        ),

        // Admin Orders (outside shell - full screen, accessed from Settings)
        GoRoute(
          path: '/admin/orders',
          name: 'admin-orders',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const AdminOrdersScreen(),
        ),

        // Admin Order Details (outside shell - full screen)
        GoRoute(
          path: '/admin/orders/:id',
          name: 'admin-order-details',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return AdminOrderDetailsScreen(orderId: id);
          },
        ),

        // ==================== ADMIN SHELL ====================
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return AdminShell(navigationShell: navigationShell);
          },
          branches: [
            // Dashboard Tab (index 0)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin',
                  name: 'admin-dashboard',
                  builder: (context, state) => const AdminDashboardScreen(),
                ),
              ],
            ),

            // Quick Actions Tab (index 1)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/quick-actions',
                  name: 'admin-quick-actions',
                  builder: (context, state) => const AdminQuickActionsScreen(),
                ),
              ],
            ),

            // Low Stock Tab (index 2)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/low-stock',
                  name: 'admin-low-stock',
                  builder: (context, state) => const AdminLowStockScreen(),
                ),
              ],
            ),

            // Settings Tab (index 3)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/settings',
                  name: 'admin-settings',
                  builder: (context, state) => const AdminSettingsScreen(),
                ),
              ],
            ),
          ],
        ),

        // ==================== USER SHELL ====================
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return MainShell(navigationShell: navigationShell);
          },
          branches: [
            // Home Tab (index 0)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/',
                  name: 'home',
                  builder: (context, state) => const HomeScreen(),
                ),
              ],
            ),

            // Categories Tab (index 1)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/categories',
                  name: 'categories',
                  builder: (context, state) => const CategoriesScreen(),
                ),
              ],
            ),

            // Cart Tab (index 2)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/cart',
                  name: 'cart',
                  builder: (context, state) => const CartScreen(),
                ),
              ],
            ),

            // Wishlist Tab (index 3)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/wishlist',
                  name: 'wishlist',
                  builder: (context, state) => const WishlistScreen(),
                ),
              ],
            ),

            // Profile Tab (index 4)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profile',
                  name: 'profile',
                  builder: (context, state) => const ProfileScreen(),
                  routes: [
                    GoRoute(
                      path: 'orders',
                      name: 'orders',
                      builder: (context, state) => const OrdersScreen(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              Text(
                'Page not found',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                state.uri.toString(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
