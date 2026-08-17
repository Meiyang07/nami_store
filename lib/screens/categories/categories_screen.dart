import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../utils/responsive.dart';
import '../../widgets/footer.dart';
import '../../widgets/mobile_navigation.dart';
import '../../widgets/navbar.dart';
import '../../widgets/responsive_layout.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();
    final cart = context.watch<CartProvider>();
    final wishlist = context.watch<WishlistProvider>();
    final auth = context.watch<AuthProvider>();
    final mobile = Responsive.isMobile(context);

    return Scaffold(
      bottomNavigationBar: mobile
          ? NamiMobileNavigation(
              currentIndex: 1,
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
            currentRoute: AppRoutes.categories,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ResponsiveContent(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 42),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Shop by Category',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Explore all available collections.',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 28),
                          if (products.homeLoading &&
                              products.categories.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(50),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          else if (products.categories.isEmpty)
                            const Center(
                              child: Text('No categories available.'),
                            )
                          else
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final count = constraints.maxWidth > 1000
                                    ? 4
                                    : constraints.maxWidth > 650
                                        ? 3
                                        : 2;

                                return GridView.builder(
                                  shrinkWrap: true,
                                  physics:
                                      const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: count,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                    childAspectRatio: 1.6,
                                  ),
                                  itemCount: products.categories.length,
                                  itemBuilder: (context, index) {
                                    final category =
                                        products.categories[index];

                                    return InkWell(
                                      borderRadius: BorderRadius.circular(14),
                                      onTap: () {
                                        Navigator.of(context).pushNamed(
                                          AppRoutes.category(category.slug),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(18),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? AppColors.darkSurface
                                              : AppColors.white,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color:
                                                Theme.of(context).brightness ==
                                                        Brightness.dark
                                                    ? AppColors.darkDivider
                                                    : AppColors.gray200,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.checkroom_outlined,
                                              size: 30,
                                            ),
                                            const SizedBox(height: 10),
                                            Text(
                                              category.name,
                                              textAlign: TextAlign.center,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                        ],
                      ),
                    ),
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

  static void _mobileNav(
    BuildContext context,
    int index,
    bool authenticated,
  ) {
    switch (index) {
      case 0:
        Navigator.of(context).pushNamed(AppRoutes.home);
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
