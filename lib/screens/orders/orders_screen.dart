import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/routes.dart';
import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../utils/responsive.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/footer.dart';
import '../../widgets/mobile_navigation.dart';
import '../../widgets/navbar.dart';
import '../../widgets/responsive_layout.dart';
import 'widgets/order_card.dart';

class OrdersScreen
    extends StatefulWidget {
  const OrdersScreen({
    super.key,
  });

  @override
  State<OrdersScreen>
      createState() =>
          _OrdersScreenState();
}

class _OrdersScreenState
    extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance
        .addPostFrameCallback(
      (_) {
        context
            .read<OrderProvider>()
            .loadOrders();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart =
        context.watch<CartProvider>();

    final wishlist =
        context.watch<
            WishlistProvider>();

    final auth =
        context.watch<AuthProvider>();

    final mobile =
        Responsive.isMobile(
      context,
    );

    return Scaffold(
      bottomNavigationBar: mobile
          ? NamiMobileNavigation(
              currentIndex: 4,
              cartCount:
                  cart.itemCount,
              wishlistCount:
                  wishlist.count,
              onTap: (index) {
                _mobileNavigation(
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
                AppRoutes.orders,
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
                          _content(),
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

  Widget _content() {
    return Consumer<OrderProvider>(
      builder: (
        context,
        provider,
        child,
      ) {
        if (provider.isLoading &&
            provider.orders.isEmpty) {
          return const SizedBox(
            height: 400,
            child: Center(
              child:
                  CircularProgressIndicator(),
            ),
          );
        }

        if (provider.errorMessage !=
                null &&
            provider.orders.isEmpty) {
          return NamiErrorState(
            title:
                'Could not load orders',
            message:
                provider.errorMessage!,
            onRetry:
                provider.loadOrders,
          );
        }

        if (provider.orders.isEmpty) {
          return NamiEmptyState(
            icon:
                Icons.receipt_long_outlined,
            title:
                'No orders yet',
            message:
                'Your completed NAMI '
                'orders will appear here.',
            actionLabel:
                'Start Shopping',
            onAction: () {
              Navigator.of(context)
                  .pushNamed(
                AppRoutes.shop,
              );
            },
          );
        }

        return Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              'My Orders',
              style:
                  AppTextStyles
                      .displayMedium(
                color:
                    _primaryColor(),
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              '${provider.orderCount} '
              '${provider.orderCount == 1 ? 'order' : 'orders'} • '
              '${provider.activeOrderCount} active',
              style:
                  AppTextStyles
                      .bodyMedium(),
            ),

            const SizedBox(
              height: 32,
            ),

            ListView.separated(
              shrinkWrap: true,
              physics:
                  const NeverScrollableScrollPhysics(),
              itemCount:
                  provider.orders.length,
              separatorBuilder: (
                context,
                index,
              ) {
                return const SizedBox(
                  height: 16,
                );
              },
              itemBuilder: (
                context,
                index,
              ) {
                final order =
                    provider.orders[index];

                return OrderCard(
                  order: order,

                  onViewDetails: () {
                    Navigator.of(context)
                        .pushNamed(
                      AppRoutes.orderDetails(
                        order.id,
                      ),
                    );
                  },

                  onReorder: () {
                    _reorder(
                      order,
                    );
                  },

                  onCancel:
                      order.canCancel
                          ? () {
                              _cancelOrder(
                                order,
                              );
                            }
                          : null,
                );
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _reorder(
    Order order,
  ) async {
    final cart =
        context.read<CartProvider>();

    var added = 0;

    for (final item
        in order.items) {
      if (!item.product.isInStock) {
        continue;
      }

      await cart.addToCart(
        item.product,
        quantity:
            item.quantity,
        selectedSize:
            item.selectedSize,
        selectedColor:
            item.selectedColor,
      );

      added++;
    }

    if (!mounted) {
      return;
    }

    if (added == 0) {
      _message(
        'None of the products '
        'are currently available.',
      );

      return;
    }

    _message(
      '$added '
      '${added == 1 ? 'product' : 'products'} '
      'added to cart.',
    );

    Navigator.of(context)
        .pushNamed(
      AppRoutes.cart,
    );
  }

  Future<void> _cancelOrder(
    Order order,
  ) async {
    final confirmed =
        await showDialog<bool>(
      context: context,
      builder: (
        dialogContext,
      ) {
        return AlertDialog(
          title:
              const Text(
            'Cancel order?',
          ),
          content: Text(
            'Are you sure you want to '
            'cancel ${order.id}?',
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
                'Keep Order',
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
                'Cancel Order',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true ||
        !mounted) {
      return;
    }

    final success =
        await context
            .read<OrderProvider>()
            .cancelOrder(
              order.id,
            );

    if (!mounted) {
      return;
    }

    _message(
      success
          ? 'Order cancelled.'
          : 'This order can no longer be cancelled.',
    );
  }

  void _mobileNavigation(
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

  Color _primaryColor() {
    return Theme.of(context)
                .brightness ==
            Brightness.dark
        ? AppColors.white
        : AppColors.black;
  }

  void _message(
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
}