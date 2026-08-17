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
import '../../widgets/responsive_layout.dart';
import 'widgets/cart_item_card.dart';
import 'widgets/cart_summary_card.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cart =
        context.watch<CartProvider>();

    final wishlist =
        context.watch<WishlistProvider>();

    final auth =
        context.watch<AuthProvider>();

    final mobile =
        Responsive.isMobile(
      context,
    );

    return Scaffold(
      bottomNavigationBar: mobile
          ? NamiMobileNavigation(
              currentIndex: 3,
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
                AppRoutes.cart,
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
                      child: cart.isEmpty
                          ? _emptyCart(
                              context,
                            )
                          : _cartContent(
                              context,
                              cart,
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

  // ===========================================================================
  // EMPTY CART
  // ===========================================================================

  Widget _emptyCart(
    BuildContext context,
  ) {
    return NamiEmptyState(
      icon:
          Icons.shopping_bag_outlined,
      title:
          'Your cart is empty',
      message:
          'Add something you love '
          'from the NAMI collection.',
      actionLabel:
          'Continue Shopping',
      onAction: () {
        Navigator.of(context)
            .pushNamed(
          AppRoutes.shop,
        );
      },
    );
  }

  // ===========================================================================
  // CART CONTENT
  // ===========================================================================

  Widget _cartContent(
    BuildContext context,
    CartProvider cart,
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
                    'Shopping Cart',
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
                    '${cart.itemCount} '
                    '${cart.itemCount == 1 ? 'item' : 'items'} '
                    'in your cart',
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
                'Clear Cart',
              ),
            ),
          ],
        ),

        const SizedBox(
          height: 30,
        ),

        if (Responsive.isDesktop(
          context,
        ))
          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _cartItems(
                  context,
                  cart,
                ),
              ),

              const SizedBox(
                width: 28,
              ),

              SizedBox(
                width: 370,
                child: _summary(
                  context,
                  cart,
                ),
              ),
            ],
          )
        else
          Column(
            children: [
              _cartItems(
                context,
                cart,
              ),

              const SizedBox(
                height: 26,
              ),

              _summary(
                context,
                cart,
              ),
            ],
          ),
      ],
    );
  }

  // ===========================================================================
  // CART ITEMS
  // ===========================================================================

  Widget _cartItems(
    BuildContext context,
    CartProvider cart,
  ) {
    return ListView.separated(
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(),
      itemCount:
          cart.items.length,
      separatorBuilder: (
        context,
        index,
      ) {
        return const SizedBox(
          height: 14,
        );
      },
      itemBuilder: (
        context,
        index,
      ) {
        final item =
            cart.items[index];

        return CartItemCard(
          item: item,

          // Open Product Details
          onProductTap: () {
            Navigator.of(context)
                .pushNamed(
              AppRoutes.productDetails(
                item.product.id,
              ),
            );
          },

          // Increase quantity
          onIncrease: () {
            cart.increaseQuantity(
              item.itemKey,
            );
          },

          // Decrease quantity
          onDecrease: () {
            cart.decreaseQuantity(
              item.itemKey,
            );
          },

          // Remove cart item
          onRemove: () async {
            await cart.removeFromCart(
              item.itemKey,
            );

            if (!context.mounted) {
              return;
            }

            _message(
              context,
              'Item removed from cart.',
            );
          },
        );
      },
    );
  }

  // ===========================================================================
  // ORDER SUMMARY
  // ===========================================================================

  Widget _summary(
    BuildContext context,
    CartProvider cart,
  ) {
    return CartSummaryCard(
      itemCount:
          cart.itemCount,

      summary:
          cart.summary,

      promoCode:
          cart.promoCode,

      hasUnavailableItems:
          cart.hasUnavailableItems,

      // Apply promo
      onApplyPromo:
          cart.applyPromoCode,

      // Remove promo
      onRemovePromo:
          cart.removePromoCode,

      // =====================================================================
      // CONNECT CART -> CHECKOUT
      // =====================================================================
      onCheckout: () {
        if (cart.isEmpty) {
          _message(
            context,
            'Your cart is empty.',
          );

          return;
        }

        if (cart.hasUnavailableItems) {
          _message(
            context,
            'Please remove unavailable '
            'items before checkout.',
          );

          return;
        }

        Navigator.of(context)
            .pushNamed(
          AppRoutes.checkout,
        );
      },
    );
  }

  // ===========================================================================
  // CLEAR CART
  // ===========================================================================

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
            'Clear cart?',
          ),
          content:
              const Text(
            'This will remove all '
            'products from your cart.',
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
                'Clear Cart',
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
        .read<CartProvider>()
        .clearCart();

    if (!context.mounted) {
      return;
    }

    _message(
      context,
      'Cart cleared.',
    );
  }

  // ===========================================================================
  // MOBILE NAVIGATION
  // ===========================================================================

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
        Navigator.of(context)
            .pushNamed(
          AppRoutes.wishlist,
        );
        break;

      case 3:
        // Already on Cart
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

  // ===========================================================================
  // SNACKBAR
  // ===========================================================================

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

  // ===========================================================================
  // COLORS
  // ===========================================================================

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