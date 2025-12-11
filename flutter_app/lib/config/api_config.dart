import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String get baseUrl => dotenv.env['API_BASE_URL'] ?? 'http://localhost:8080';

  // Auth endpoints
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';

  // Product endpoints
  static const String products = '/api/products';

  // Category endpoints
  static const String categories = '/api/categories';

  // Banner endpoints
  static const String banners = '/api/banners';

  // Brand endpoints
  static const String brands = '/api/brands';

  // Order endpoints
  static const String orders = '/orders';
  static const String myOrders = '/orders/me';

  // Admin endpoints
  static const String adminOrders = '/admin/orders';
  static const String adminLowStock = '/admin/low-stock';

  // Attribute endpoints
  static const String attributeTypes = '/api/attributes/types';
  static const String attributeValues = '/api/attributes/values';

  // Upload endpoints
  static const String uploadProduct = '/api/upload/product';
  static const String uploadCategory = '/api/upload/category';
  static const String uploadBrand = '/api/upload/brand';
  static const String uploadVariant = '/api/upload/variant';
  static const String uploadBanner = '/api/upload/banner';
  static const String uploadDelete = '/api/upload';

  // Admin banner endpoints
  static const String adminBanners = '/admin/banners';
}
