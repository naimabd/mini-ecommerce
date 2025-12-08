import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'l10n/generated/app_localizations.dart';

import 'config/theme.dart';
import 'config/router.dart';
import 'providers/attribute_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/product_provider.dart';
import 'providers/order_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/wishlist_provider.dart';
import 'repositories/api_service.dart';
import 'repositories/attribute_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/product_repository.dart';
import 'repositories/order_repository.dart';
import 'repositories/upload_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Hive.initFlutter();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final ApiService _apiService;
  late final AuthRepository _authRepository;
  late final ProductRepository _productRepository;
  late final OrderRepository _orderRepository;
  late final AttributeRepository _attributeRepository;
  late final UploadRepository _uploadRepository;
  late final AuthProvider _authProvider;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    // Create API service and repositories once
    _apiService = ApiService();
    _authRepository = AuthRepository(_apiService);
    _productRepository = ProductRepository(_apiService);
    _orderRepository = OrderRepository(_apiService);
    _attributeRepository = AttributeRepository(_apiService);
    _uploadRepository = UploadRepository(_apiService);
    _authProvider = AuthProvider(_authRepository)..loadStoredUser();
    // Create router once - it will use refreshListenable for auth changes
    _router = AppRouter.router(_authProvider);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        Provider.value(value: _productRepository),
        ChangeNotifierProvider(create: (_) => ProductProvider(_productRepository)),
        ChangeNotifierProvider(create: (_) => OrderProvider(_orderRepository)),
        ChangeNotifierProvider(create: (_) => AttributeProvider(_attributeRepository)),
        ChangeNotifierProvider(create: (_) => WishlistProvider()..init()),
        Provider.value(value: _uploadRepository),
      ],
      child: Consumer2<ThemeProvider, LocaleProvider>(
        builder: (context, themeProvider, localeProvider, child) {
          return MaterialApp.router(
            title: 'Mini Ecommerce',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            locale: localeProvider.locale,
            supportedLocales: LocaleProvider.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
