import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/app_constants.dart';
import 'config/app_theme.dart';
import 'config/routes.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'providers/product_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/wishlist_provider.dart';
import 'services/admin_service.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/cart_service.dart';
import 'services/product_service.dart';
import 'services/storage_service.dart';

class NamiStoreApp
    extends StatelessWidget {
  const NamiStoreApp({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>(
          create: (_) =>
              ApiService(),
          dispose: (
            _,
            apiService,
          ) {
            apiService.dispose();
          },
        ),

        Provider<
            StorageService>(
          create: (_) =>
              StorageService(),
        ),

        Provider<CartService>(
          create: (_) =>
              const CartService(),
        ),

        Provider<
            ProductService>(
          create: (context) =>
              ProductService(
            context.read<
                ApiService>(),
          ),
        ),

        Provider<AuthService>(
          create: (context) =>
              AuthService(
            context.read<
                ApiService>(),
          ),
        ),

        Provider<AdminService>(
          create: (_) =>
              AdminService(),
          dispose: (
            _,
            service,
          ) {
            service.dispose();
          },
        ),

        ChangeNotifierProvider<
            ProductProvider>(
          lazy: false,
          create: (context) =>
              ProductProvider(
            context.read<
                ProductService>(),
          )..loadInitialData(),
        ),

        ChangeNotifierProvider<
            CartProvider>(
          lazy: false,
          create: (context) =>
              CartProvider(
            context.read<
                StorageService>(),
            context.read<
                CartService>(),
          )..loadCart(),
        ),

        ChangeNotifierProvider<
            WishlistProvider>(
          lazy: false,
          create: (context) =>
              WishlistProvider(
            context.read<
                StorageService>(),
          )..loadWishlist(),
        ),

        ChangeNotifierProvider<
            OrderProvider>(
          lazy: false,
          create: (context) =>
              OrderProvider(
            context.read<
                StorageService>(),
          )..loadOrders(),
        ),

        ChangeNotifierProvider<
            AuthProvider>(
          lazy: false,
          create: (context) =>
              AuthProvider(
            context.read<
                AuthService>(),
            context.read<
                StorageService>(),
          )..loadSavedSession(),
        ),

        ChangeNotifierProvider<
            ThemeProvider>(
          lazy: false,
          create: (context) =>
              ThemeProvider(
            context.read<
                StorageService>(),
          )..loadTheme(),
        ),

        ChangeNotifierProvider<
            AdminProvider>(
          create: (context) =>
              AdminProvider(
            context.read<
                ProductService>(),
            context.read<
                AdminService>(),
          ),
        ),
      ],
      child:
          const _NamiMaterialApp(),
    );
  }
}

class _NamiMaterialApp
    extends StatelessWidget {
  const _NamiMaterialApp();

  @override
  Widget build(BuildContext context) {
    final themeMode =
        context.select<
            ThemeProvider,
            ThemeMode>(
      (provider) =>
          provider.themeMode,
    );

    return MaterialApp(
      title:
          AppConstants.appName,
      debugShowCheckedModeBanner:
          false,
      theme:
          AppTheme.lightTheme,
      darkTheme:
          AppTheme.darkTheme,
      themeMode:
          themeMode,
      initialRoute:
          AppRoutes.home,
      onGenerateRoute:
          AppRoutes.onGenerateRoute,
    );
  }
}