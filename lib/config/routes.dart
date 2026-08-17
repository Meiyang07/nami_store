import 'package:flutter/material.dart';

import '../providers/product_provider.dart';

import '../screens/admin/admin_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/categories/categories_screen.dart';
import '../screens/checkout/checkout_screen.dart';
import '../screens/errors/not_found_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/info/about_screen.dart';
import '../screens/info/contact_screen.dart';
import '../screens/info/legal_page_screen.dart';
import '../screens/orders/order_details_screen.dart';
import '../screens/orders/orders_screen.dart';
import '../screens/product_details/product_details_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/shop/shop_screen.dart';
import '../screens/wishlist/wishlist_screen.dart';

class AppRoutes {
  AppRoutes._();

  // ===========================================================================
  // STORE
  // ===========================================================================

  static const String home = '/';

  static const String shop = '/shop';

  static const String men = '/men';

  static const String women = '/women';

  static const String unisex = '/unisex';

  static const String categories =
      '/categories';

  static const String newArrivals =
      '/new-arrivals';

  static const String search =
      '/search';

  // ===========================================================================
  // SHOPPING
  // ===========================================================================

  static const String cart =
      '/cart';

  static const String wishlist =
      '/wishlist';

  static const String checkout =
      '/checkout';

  // ===========================================================================
  // AUTH
  // ===========================================================================

  static const String login =
      '/login';

  static const String register =
      '/register';

  static const String forgotPassword =
      '/forgot-password';

  // ===========================================================================
  // ACCOUNT
  // ===========================================================================

  static const String profile =
      '/profile';

  static const String orders =
      '/orders';

  // ===========================================================================
  // INFORMATION
  // ===========================================================================

  static const String about =
      '/about';

  static const String contact =
      '/contact';

  static const String privacyPolicy =
      '/privacy-policy';

  static const String terms =
      '/terms';

  // ===========================================================================
  // ADMIN
  // ===========================================================================

  static const String admin =
      '/admin';

  // ===========================================================================
  // DYNAMIC ROUTES
  // ===========================================================================

  static String productDetails(
    int productId,
  ) {
    return '/product/$productId';
  }

  static String category(
    String categoryName,
  ) {
    return '/category/'
        '${Uri.encodeComponent(categoryName)}';
  }

  static String orderDetails(
    String orderId,
  ) {
    return '/orders/'
        '${Uri.encodeComponent(orderId)}';
  }

  // ===========================================================================
  // GENERATOR
  // ===========================================================================

  static Route<dynamic> onGenerateRoute(
    RouteSettings settings,
  ) {
    final routeName =
        settings.name ?? home;

    switch (routeName) {
      // STORE

      case home:
        return _fadeRoute(
          const HomeScreen(),
          settings,
        );

      case shop:
        return _fadeRoute(
          const ShopScreen(
            title: 'Shop',
          ),
          settings,
        );

      case search:
        return _fadeRoute(
          const ShopScreen(
            title:
                'Search Products',
          ),
          settings,
        );

      case categories:
        return _fadeRoute(
          const CategoriesScreen(),
          settings,
        );

      case newArrivals:
        return _fadeRoute(
          const ShopScreen(
            title:
                'New Arrivals',
            initialSort:
                ProductSortOption.newest,
          ),
          settings,
        );

      case men:
        return _fadeRoute(
          const ShopScreen(
            title:
                "Men's Fashion",
            initialCategoryGroup: [
              'mens-shirts',
              'mens-shoes',
              'mens-watches',
            ],
          ),
          settings,
        );

      case women:
        return _fadeRoute(
          const ShopScreen(
            title:
                "Women's Fashion",
            initialCategoryGroup: [
              'tops',
              'womens-bags',
              'womens-dresses',
              'womens-jewellery',
              'womens-shoes',
              'womens-watches',
            ],
          ),
          settings,
        );

      case unisex:
        return _fadeRoute(
          const ShopScreen(
            title:
                'Unisex Edit',
            initialCategoryGroup: [
              'sports-accessories',
              'sunglasses',
            ],
          ),
          settings,
        );

      // AUTH

      case login:
        return _fadeRoute(
          const LoginScreen(),
          settings,
        );

      case register:
        return _fadeRoute(
          const RegisterScreen(),
          settings,
        );

      case forgotPassword:
        return _fadeRoute(
          const ForgotPasswordScreen(),
          settings,
        );

      // ACCOUNT

      case profile:
        return _fadeRoute(
          const ProfileScreen(),
          settings,
        );

      case orders:
        return _fadeRoute(
          const OrdersScreen(),
          settings,
        );

      // SHOPPING

      case cart:
        return _fadeRoute(
          const CartScreen(),
          settings,
        );

      case wishlist:
        return _fadeRoute(
          const WishlistScreen(),
          settings,
        );

      case checkout:
        return _fadeRoute(
          const CheckoutScreen(),
          settings,
        );

      // INFORMATION

      case about:
        return _fadeRoute(
          const AboutScreen(),
          settings,
        );

      case contact:
        return _fadeRoute(
          const ContactScreen(),
          settings,
        );

      case privacyPolicy:
        return _fadeRoute(
          const LegalPageScreen(
            type:
                LegalDocumentType.privacy,
          ),
          settings,
        );

      case terms:
        return _fadeRoute(
          const LegalPageScreen(
            type:
                LegalDocumentType.terms,
          ),
          settings,
        );

      // ADMIN

      case admin:
        return _fadeRoute(
          const AdminScreen(),
          settings,
        );
    }

    // =========================================================================
    // PRODUCT DETAILS
    // =========================================================================

    if (routeName.startsWith(
      '/product/',
    )) {
      final idText =
          routeName.substring(
        '/product/'.length,
      );

      final productId =
          int.tryParse(
        idText,
      );

      if (productId != null &&
          productId > 0) {
        return _fadeRoute(
          ProductDetailsScreen(
            productId:
                productId,
          ),
          settings,
        );
      }

      return _notFound(
        routeName,
        settings,
      );
    }

    // =========================================================================
    // CATEGORY
    // =========================================================================

    if (routeName.startsWith(
      '/category/',
    )) {
      final encoded =
          routeName.substring(
        '/category/'.length,
      );

      if (encoded.isNotEmpty) {
        final categorySlug =
            Uri.decodeComponent(
          encoded,
        );

        return _fadeRoute(
          ShopScreen(
            title:
                _humanize(
              categorySlug,
            ),
            initialCategory:
                categorySlug,
          ),
          settings,
        );
      }

      return _notFound(
        routeName,
        settings,
      );
    }

    // =========================================================================
    // ORDER DETAILS
    // =========================================================================

    if (routeName.startsWith(
      '/orders/',
    )) {
      final encoded =
          routeName.substring(
        '/orders/'.length,
      );

      if (encoded.isNotEmpty) {
        final orderId =
            Uri.decodeComponent(
          encoded,
        );

        return _fadeRoute(
          OrderDetailsScreen(
            orderId:
                orderId,
          ),
          settings,
        );
      }

      return _notFound(
        routeName,
        settings,
      );
    }

    return _notFound(
      routeName,
      settings,
    );
  }

  // ===========================================================================
  // NOT FOUND
  // ===========================================================================

  static Route<dynamic> _notFound(
    String routeName,
    RouteSettings settings,
  ) {
    return _fadeRoute(
      NotFoundScreen(
        routeName:
            routeName,
      ),
      settings,
    );
  }

  // ===========================================================================
  // HUMANIZE
  // ===========================================================================

  static String _humanize(
    String value,
  ) {
    return value
        .split('-')
        .where(
          (word) =>
              word.isNotEmpty,
        )
        .map(
          (word) {
            return '${word[0].toUpperCase()}'
                '${word.substring(1)}';
          },
        )
        .join(' ');
  }

  // ===========================================================================
  // TRANSITION
  // ===========================================================================

  static PageRouteBuilder<dynamic>
      _fadeRoute(
    Widget page,
    RouteSettings settings,
  ) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration:
          const Duration(
        milliseconds: 200,
      ),
      reverseTransitionDuration:
          const Duration(
        milliseconds: 160,
      ),
      pageBuilder: (
        context,
        animation,
        secondaryAnimation,
      ) {
        return page;
      },
      transitionsBuilder: (
        context,
        animation,
        secondaryAnimation,
        child,
      ) {
        return FadeTransition(
          opacity:
              animation,
          child:
              child,
        );
      },
    );
  }
}