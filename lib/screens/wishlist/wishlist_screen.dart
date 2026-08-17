import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../utils/responsive.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/footer.dart';
import '../../widgets/mobile_navigation.dart';
import '../../widgets/navbar.dart';
import '../../widgets/product_card.dart';
import '../../widgets/responsive_layout.dart';

class WishlistScreen
    extends StatelessWidget {
  const WishlistScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final wishlist =
        context.watch<
            WishlistProvider>();

    final cart =
        context.watch<CartProvider>();

    final auth =
        context.watch<AuthProvider>();

    final mobile =
        Responsive.isMobile(
      context,
    );

    return Scaffold(
      bottomNavigationBar: mobile
          ? NamiMobileNavigation(
              currentIndex: 2,
              cartCount:
                  cart.itemCount,
              wishlistCount:
                  wishlist.count,
              onTap: (index) {
                _handleMobileNav(
                  context,
                  index,
                  auth.isAuthenticated,
                );
              },
            )
          : null,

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
                AppRoutes.wishlist,
          ),

          Expanded(
            child:
                SingleChildScrollView(
              child: Column(
                children: [
                  ResponsiveContent(
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 42,
                      ),
                      child:
                          wishlist.isEmpty
                              ? _empty(
                                  context,
                                )
                              : _content(
                                  context,
                                  wishlist,
                                ),
                    ),
                  ),

                  const SizedBox(
                    height: 30,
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

  Widget _empty(
    BuildContext context,
  ) {
    return NamiEmptyState(
      icon:
          Icons.favorite_border,
      title:
          'Your wishlist is empty',
      message:
          'Save products you love '
          'and come back to them later.',
      actionLabel:
          'Explore Products',
      onAction: () {
        Navigator.of(context)
            .pushNamed(
          AppRoutes.shop,
        );
      },
    );
  }

  Widget _content(
    BuildContext context,
    WishlistProvider wishlist,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment:
              CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    'Wishlist',
                    style:
                        AppTextStyles
                            .displayMedium(
                      color:
                          _primaryColor(
                        context,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  Text(
                    '${wishlist.count} '
                    '${wishlist.count == 1 ? 'saved product' : 'saved products'}',
                    style:
                        AppTextStyles
                            .bodyMedium(),
                  ),
                ],
              ),
            ),

            TextButton.icon(
              onPressed: () {
                _confirmClear(
                  context,
                );
              },
              icon: const Icon(
                Icons
                    .delete_sweep_outlined,
              ),
              label:
                  const Text(
                'Clear Wishlist',
              ),
            ),
          ],
        ),

        const SizedBox(height: 30),

        ResponsiveGrid(
          itemCount:
              wishlist.products.length,
          itemBuilder: (
            context,
            index,
          ) {
            final product =
                wishlist.products[index];

            return ProductCard(
              product: product,

              isWishlisted: true,

              onTap: () {
                Navigator.of(context)
                    .pushNamed(
                  AppRoutes.productDetails(
                    product.id,
                  ),
                );
              },

              onWishlistPressed:
                  () async {
                await context
                    .read<
                        WishlistProvider>()
                    .removeFromWishlist(
                      product.id,
                    );

                if (!context.mounted) {
                  return;
                }

                _message(
                  context,
                  'Removed from wishlist.',
                );
              },

              onAddToCart:
                  () async {
                if (!product.isInStock) {
                  _message(
                    context,
                    'This product is currently '
                    'out of stock.',
                  );

                  return;
                }

                await context
                    .read<CartProvider>()
                    .addToCart(
                      product,
                    );

                if (!context.mounted) {
                  return;
                }

                await context
                    .read<
                        WishlistProvider>()
                    .removeFromWishlist(
                      product.id,
                    );

                if (!context.mounted) {
                  return;
                }

                _message(
                  context,
                  '${product.title} moved to cart.',
                );
              },
            );
          },
        ),
      ],
    );
  }

  Future<void> _confirmClear(
    BuildContext context,
  ) async {
    final clear =
        await showDialog<bool>(
      context: context,
      builder: (
        dialogContext,
      ) {
        return AlertDialog(
          title:
              const Text(
            'Clear wishlist?',
          ),
          content:
              const Text(
            'All saved products '
            'will be removed.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(
                  false,
                );
              },
              child:
                  const Text(
                'Cancel',
              ),
            ),

            FilledButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(
                  true,
                );
              },
              child:
                  const Text(
                'Clear Wishlist',
              ),
            ),
          ],
        );
      },
    );

    if (clear != true ||
        !context.mounted) {
      return;
    }

    await context
        .read<WishlistProvider>()
        .clearWishlist();
  }

  void _handleMobileNav(
    BuildContext context,
    int index,
    bool authenticated,
  ) {
    switch (index) {
      case 0:
        Navigator.of(context)
            .pushNamed(
          AppRoutes.home,
        );
        break;

      case 1:
        Navigator.of(context)
            .pushNamed(
          AppRoutes.shop,
        );
        break;

      case 2:
        break;

      case 3:
        Navigator.of(context)
            .pushNamed(
          AppRoutes.cart,
        );
        break;

      case 4:
        Navigator.of(context)
            .pushNamed(
          authenticated
              ? AppRoutes.profile
              : AppRoutes.login,
        );
        break;
    }
  }

  void _message(
    BuildContext context,
    String message,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
          ),
        ),
      );
  }

  Color _primaryColor(
    BuildContext context,
  ) {
    return Theme.of(context)
                .brightness ==
            Brightness.dark
        ? AppColors.white
        : AppColors.black;
  }
}