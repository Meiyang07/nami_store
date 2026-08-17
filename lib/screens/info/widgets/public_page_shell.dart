import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/auth_provider.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/wishlist_provider.dart';
import '../../../widgets/footer.dart';
import '../../../widgets/navbar.dart';
import '../../../widgets/responsive_layout.dart';

class PublicPageShell extends StatelessWidget {
  final String currentRoute;

  final Widget child;

  const PublicPageShell({
    super.key,
    required this.currentRoute,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final auth =
        context.watch<AuthProvider>();

    final cart =
        context.watch<CartProvider>();

    final wishlist =
        context.watch<WishlistProvider>();

    return Scaffold(
      body: Column(
        children: [
          NamiNavbar(
            cartCount:
                cart.itemCount,
            wishlistCount:
                wishlist.count,
            isAuthenticated:
                auth.isAuthenticated,
            currentRoute:
                currentRoute,
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ResponsiveContent(
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 50,
                      ),
                      child: child,
                    ),
                  ),

                  const SizedBox(
                    height: 50,
                  ),

                  const NamiFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}