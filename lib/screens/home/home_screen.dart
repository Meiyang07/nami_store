import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../config/routes.dart';
import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../utils/responsive.dart';
import '../../widgets/footer.dart';
import '../../widgets/mobile_navigation.dart';
import '../../widgets/navbar.dart';
import '../../widgets/product_card.dart';
import '../../widgets/responsive_layout.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _featuredCategories = [
    ('mens-shirts', "Men's Shirts"),
    ('womens-dresses', "Women's Dresses"),
    ('mens-shoes', "Men's Shoes"),
    ('womens-bags', "Women's Bags"),
    ('sunglasses', 'Accessories'),
    ('beauty', 'Beauty'),
  ];

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();
    final cart = context.watch<CartProvider>();
    final wishlist = context.watch<WishlistProvider>();
    final auth = context.watch<AuthProvider>();
    final mobile = Responsive.isMobile(context);

    final all = products.allProducts;
    final newArrivals = all.take(8).toList();
    final trending = [...all]
      ..sort((a, b) => b.rating.compareTo(a.rating));
    final featured = all
        .where((p) => p.discountPercentage > 10)
        .take(8)
        .toList();

    return Scaffold(
      bottomNavigationBar: mobile
          ? NamiMobileNavigation(
              currentIndex: 0,
              cartCount: cart.itemCount,
              wishlistCount: wishlist.count,
              onTap: (index) => _mobileNav(
                context,
                index,
                auth.isAuthenticated,
              ),
            )
          : null,
      body: Column(
        children: [
          NamiNavbar(
            cartCount: cart.itemCount,
            wishlistCount: wishlist.count,
            isAuthenticated: auth.isAuthenticated,
            currentRoute: AppRoutes.home,
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: products.loadInitialData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _hero(context),
                    ResponsiveContent(
                      child: Column(
                        children: [
                          const SizedBox(height: 48),
                          _sectionHeader(
                            context,
                            title: 'Shop by Category',
                            subtitle: 'Find your next favorite piece.',
                            actionLabel: 'View All',
                            onAction: () => Navigator.of(context).pushNamed(
                              AppRoutes.categories,
                            ),
                          ),
                          const SizedBox(height: 22),
                          _categoryGrid(context),
                          const SizedBox(height: 58),
                          if (products.homeLoading && all.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(50),
                              child: CircularProgressIndicator(),
                            )
                          else if (products.homeError != null && all.isEmpty)
                            _errorBox(context, products.homeError!)
                          else ...[
                            _productSection(
                              context,
                              title: 'New Arrivals',
                              subtitle: 'Fresh styles just added.',
                              products: newArrivals,
                              wishlist: wishlist,
                              cart: cart,
                              onViewAll: () => Navigator.of(context).pushNamed(
                                AppRoutes.newArrivals,
                              ),
                            ),
                            const SizedBox(height: 58),
                            _promo(context),
                            const SizedBox(height: 58),
                            _productSection(
                              context,
                              title: 'Trending Now',
                              subtitle: 'Highly rated picks customers love.',
                              products: trending.take(8).toList(),
                              wishlist: wishlist,
                              cart: cart,
                              onViewAll: () => Navigator.of(context).pushNamed(
                                AppRoutes.shop,
                              ),
                            ),
                            const SizedBox(height: 58),
                            _productSection(
                              context,
                              title: 'Featured Deals',
                              subtitle: 'Selected products with extra value.',
                              products: featured,
                              wishlist: wishlist,
                              cart: cart,
                              onViewAll: () => Navigator.of(context).pushNamed(
                                AppRoutes.shop,
                              ),
                            ),
                          ],
                          const SizedBox(height: 58),
                          _benefits(context),
                          const SizedBox(height: 58),
                          _newsletter(context),
                          const SizedBox(height: 60),
                        ],
                      ),
                    ),
                    const NamiFooter(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      color: dark ? AppColors.darkSurface : AppColors.offWhite,
      child: ResponsiveContent(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: Responsive.isMobile(context) ? 55 : 85,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 800;

              final copy = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/nami_logo.png',
                    height: 50,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Wear Your Story.',
                    style: Theme.of(context)
                        .textTheme
                        .displayMedium
                        ?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                        ),
                  ),
                  const SizedBox(height: 18),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Text(
                      'Modern everyday fashion with a clean, premium shopping experience.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushNamed(AppRoutes.shop);
                        },
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('SHOP NOW'),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.newArrivals,
                          );
                        },
                        child: const Text('NEW ARRIVALS'),
                      ),
                    ],
                  ),
                ],
              );

              if (compact) return copy;

              return Row(
                children: [
                  Expanded(flex: 6, child: copy),
                  const SizedBox(width: 40),
                  Expanded(
                    flex: 4,
                    child: Container(
                      width: 330,
                      height: 330,
                      decoration: const BoxDecoration(
                        color: AppColors.black,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(15),
                      alignment: Alignment.center,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.white,
                            width: 2,
                          ),
                        ),
                        padding: const EdgeInsets.all(50),
                        child: Image.asset(
                          'assets/images/nami_logo.png',
                          fit: BoxFit.contain,
                          color: AppColors.white,
                          colorBlendMode: BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _categoryGrid(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth > 1000
            ? 3
            : constraints.maxWidth > 600
                ? 3
                : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1.8,
          ),
          itemCount: _featuredCategories.length,
          itemBuilder: (context, index) {
            final data = _featuredCategories[index];

            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                Navigator.of(context).pushNamed(
                  AppRoutes.category(data.$1),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.checkroom_outlined, size: 30),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        data.$2,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Icon(Icons.arrow_forward),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _productSection(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<Product> products,
    required WishlistProvider wishlist,
    required CartProvider cart,
    required VoidCallback onViewAll,
  }) {
    if (products.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        _sectionHeader(
          context,
          title: title,
          subtitle: subtitle,
          actionLabel: 'View All',
          onAction: onViewAll,
        ),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final count = constraints.maxWidth > 1100
                ? 4
                : constraints.maxWidth > 720
                    ? 3
                    : 2;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: count,
                crossAxisSpacing: 16,
                mainAxisSpacing: 20,
                childAspectRatio: count == 2 ? 0.56 : 0.62,
              ),
              itemBuilder: (context, index) {
                final product = products[index];

                return ProductCard(
                  product: product,
                  isWishlisted: wishlist.isWishlisted(product.id),
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.productDetails(product.id),
                    );
                  },
                  onWishlistPressed: () {
                    wishlist.toggleWishlist(product);
                  },
                  onAddToCart: () {
                    cart.addToCart(product);
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _sectionHeader(
    BuildContext context, {
    required String title,
    required String subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel),
          ),
      ],
    );
  }

  Widget _promo(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: AppColors.black,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 18,
        spacing: 22,
        children: [
          SizedBox(
            width: 600,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Save 15% with WELCOME15',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Use the promo code in your cart before checkout.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.gray300),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.shop),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.white,
              foregroundColor: AppColors.black,
            ),
            child: const Text('EXPLORE PRODUCTS'),
          ),
        ],
      ),
    );
  }

  Widget _benefits(BuildContext context) {
    const items = [
      (Icons.local_shipping_outlined, 'Delivery', 'Across Nepal'),
      (Icons.refresh_outlined, 'Easy Returns', 'Simple return information'),
      (Icons.lock_outline, 'Secure Checkout', 'Demo-safe payment flow'),
      (Icons.favorite_border, 'Wishlist', 'Save what you love'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth > 850 ? 4 : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1.65,
          ),
          itemBuilder: (context, index) {
            final item = items[index];

            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.$1),
                  const SizedBox(height: 10),
                  Text(
                    item.$2,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.$3,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _newsletter(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            'Join the NAMI List',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'Get updates about new drops and featured collections.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: const Text(
              'Newsletter signup is a demo UI in this project.',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorBox(BuildContext context, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.error),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message),
    );
  }

  static void _mobileNav(
    BuildContext context,
    int index,
    bool authenticated,
  ) {
    switch (index) {
      case 0:
        break;
      case 1:
        Navigator.of(context).pushNamed(AppRoutes.shop);
        break;
      case 2:
        Navigator.of(context).pushNamed(AppRoutes.wishlist);
        break;
      case 3:
        Navigator.of(context).pushNamed(AppRoutes.cart);
        break;
      case 4:
        Navigator.of(context).pushNamed(
          authenticated ? AppRoutes.profile : AppRoutes.login,
        );
        break;
    }
  }
}
