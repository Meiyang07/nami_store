import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_text_styles.dart';
import '../../config/routes.dart';
import '../../models/order.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/responsive_layout.dart';
import 'widgets/order_status_badge.dart';
import 'widgets/order_tracking_timeline.dart';

class OrderDetailsScreen
    extends StatefulWidget {
  final String orderId;

  const OrderDetailsScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderDetailsScreen>
      createState() =>
          _OrderDetailsScreenState();
}

class _OrderDetailsScreenState
    extends State<OrderDetailsScreen> {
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
    return Scaffold(
      appBar: AppBar(
        title:
            const Text(
          'Order Details',
        ),
      ),
      body:
          SingleChildScrollView(
        child: ResponsiveContent(
          maxWidth: 1100,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(
              vertical: 34,
            ),
            child:
                Consumer<OrderProvider>(
              builder: (
                context,
                provider,
                child,
              ) {
                final order =
                    provider.findById(
                  widget.orderId,
                );

                if (provider.isLoading &&
                    order == null) {
                  return const SizedBox(
                    height: 400,
                    child: Center(
                      child:
                          CircularProgressIndicator(),
                    ),
                  );
                }

                if (order == null) {
                  return NamiEmptyState(
                    icon:
                        Icons.receipt_long_outlined,
                    title:
                        'Order not found',
                    message:
                        'This order could not be found.',
                    actionLabel:
                        'View Orders',
                    onAction: () {
                      Navigator.of(context)
                          .pushReplacementNamed(
                        AppRoutes.orders,
                      );
                    },
                  );
                }

                return _content(
                  order,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(
    Order order,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    order.id,
                    style:
                        AppTextStyles
                            .displayMedium(),
                  ),

                  const SizedBox(
                    height: 7,
                  ),

                  Text(
                    'Placed on '
                    '${_formatDate(order.createdAt)}',
                    style:
                        AppTextStyles
                            .bodyMedium(),
                  ),
                ],
              ),
            ),

            OrderStatusBadge(
              status: order.status,
            ),
          ],
        ),

        if (order.estimatedDelivery !=
                null &&
            !order.isCancelled &&
            !order.isDelivered) ...[
          const SizedBox(
            height: 18,
          ),

          Container(
            width:
                double.infinity,
            padding:
                const EdgeInsets.all(
              14,
            ),
            decoration:
                BoxDecoration(
              color:
                  AppColors.gray100,
              borderRadius:
                  BorderRadius.circular(
                10,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons
                      .local_shipping_outlined,
                ),

                const SizedBox(
                  width: 10,
                ),

                Text(
                  'Estimated delivery: '
                  '${_formatDate(order.estimatedDelivery!)}',
                  style:
                      AppTextStyles
                          .bodyMedium(
                    color:
                        AppColors.black,
                  ).copyWith(
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(
          height: 34,
        ),

        if (MediaQuery.sizeOf(context)
                .width >=
            900)
          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child:
                    _leftColumn(
                  order,
                ),
              ),

              const SizedBox(
                width: 28,
              ),

              Expanded(
                flex: 2,
                child:
                    _rightColumn(
                  order,
                ),
              ),
            ],
          )
        else ...[
          _leftColumn(order),

          const SizedBox(
            height: 24,
          ),

          _rightColumn(order),
        ],

        const SizedBox(
          height: 30,
        ),

        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: () {
                _reorder(
                  order,
                );
              },
              icon: const Icon(
                Icons.refresh,
              ),
              label:
                  const Text(
                'REORDER',
              ),
            ),

            if (order.canCancel)
              OutlinedButton.icon(
                onPressed: () {
                  _cancel(
                    order,
                  );
                },
                icon: const Icon(
                  Icons.close,
                ),
                label:
                    const Text(
                  'CANCEL ORDER',
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _leftColumn(
    Order order,
  ) {
    return Column(
      children: [
        _card(
          title:
              'Order Items',
          child: Column(
            children:
                order.items.map(
              (item) {
                return Padding(
                  padding:
                      const EdgeInsets.only(
                    bottom: 16,
                  ),
                  child: Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.of(context)
                              .pushNamed(
                            AppRoutes.productDetails(
                              item.product.id,
                            ),
                          );
                        },
                        child: ClipRRect(
                          borderRadius:
                              BorderRadius.circular(
                            8,
                          ),
                          child: SizedBox(
                            width: 82,
                            height: 92,
                            child:
                                CachedNetworkImage(
                              imageUrl:
                                  item.product.thumbnail,
                              fit:
                                  BoxFit.cover,
                              errorWidget: (
                                context,
                                url,
                                error,
                              ) {
                                return Container(
                                  color:
                                      AppColors.gray100,
                                  child:
                                      const Icon(
                                    Icons
                                        .image_outlined,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(
                        width: 14,
                      ),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.product.title,
                              style:
                                  AppTextStyles.title(),
                            ),

                            const SizedBox(
                              height: 6,
                            ),

                            Text(
                              'Quantity: '
                              '${item.quantity}',
                              style:
                                  AppTextStyles
                                      .bodySmall(),
                            ),

                            if (item.selectedSize !=
                                null)
                              Text(
                                'Size: '
                                '${item.selectedSize}',
                                style:
                                    AppTextStyles
                                        .bodySmall(),
                              ),

                            if (item.selectedColor !=
                                null)
                              Text(
                                'Color: '
                                '${item.selectedColor}',
                                style:
                                    AppTextStyles
                                        .bodySmall(),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        width: 10,
                      ),

                      Text(
                        AppConstants.formatNpr(
                          item.subtotal,
                        ),
                        style:
                            AppTextStyles.price(),
                      ),
                    ],
                  ),
                );
              },
            ).toList(),
          ),
        ),

        const SizedBox(
          height: 20,
        ),

        _card(
          title:
              'Shipping Address',
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                order.shippingAddress
                    .fullName,
                style:
                    AppTextStyles.title(),
              ),

              const SizedBox(
                height: 8,
              ),

              Text(
                order.shippingAddress
                    .formattedAddress,
                style:
                    AppTextStyles
                        .bodyMedium(),
              ),

              const SizedBox(
                height: 6,
              ),

              Text(
                order.shippingAddress
                    .phone,
              ),

              Text(
                order.shippingAddress
                    .email,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _rightColumn(
    Order order,
  ) {
    return Column(
      children: [
        _card(
          title:
              'Order Tracking',
          child:
              OrderTrackingTimeline(
            status:
                order.status,
          ),
        ),

        const SizedBox(
          height: 20,
        ),

        _card(
          title:
              'Payment Summary',
          child: Column(
            children: [
              _summaryRow(
                'Payment Method',
                order.paymentMethod,
              ),

              const SizedBox(
                height: 12,
              ),

              _summaryRow(
                'Subtotal',
                AppConstants
                    .formatNpr(
                  order.subtotal,
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              _summaryRow(
                'Discount',
                order.discount > 0
                    ? '-${AppConstants.formatNpr(order.discount)}'
                    : AppConstants
                        .formatNpr(0),
              ),

              const SizedBox(
                height: 12,
              ),

              _summaryRow(
                'Delivery',
                order.deliveryFee == 0
                    ? 'FREE'
                    : AppConstants
                        .formatNpr(
                        order.deliveryFee,
                      ),
              ),

              const SizedBox(
                height: 12,
              ),

              _summaryRow(
                'Tax',
                AppConstants
                    .formatNpr(
                  order.tax,
                ),
              ),

              const SizedBox(
                height: 16,
              ),

              const Divider(),

              const SizedBox(
                height: 16,
              ),

              _summaryRow(
                'Grand Total',
                AppConstants
                    .formatNpr(
                  order.total,
                ),
                bold: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _card({
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(
        20,
      ),
      decoration: BoxDecoration(
        border: Border.all(
          color:
              AppColors.gray200,
        ),
        borderRadius:
            BorderRadius.circular(
          14,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style:
                AppTextStyles
                    .headingSmall(),
          ),

          const SizedBox(
            height: 20,
          ),

          child,
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool bold = false,
  }) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style:
                AppTextStyles
                    .bodyMedium(),
          ),
        ),

        Flexible(
          child: Text(
            value,
            textAlign:
                TextAlign.right,
            style: bold
                ? AppTextStyles
                    .headingSmall()
                : AppTextStyles
                    .bodyMedium()
                    .copyWith(
                    fontWeight:
                        FontWeight.w600,
                  ),
          ),
        ),
      ],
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
        'No products from this '
        'order are currently available.',
      );

      return;
    }

    Navigator.of(context)
        .pushNamed(
      AppRoutes.cart,
    );
  }

  Future<void> _cancel(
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
          content:
              const Text(
            'Once cancelled, this order '
            'will no longer continue '
            'through delivery.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(false);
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
                ).pop(true);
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
          : 'Order cannot be cancelled.',
    );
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

  String _formatDate(
    DateTime date,
  ) {
    final day =
        date.day
            .toString()
            .padLeft(
              2,
              '0',
            );

    final month =
        date.month
            .toString()
            .padLeft(
              2,
              '0',
            );

    return '$day/$month/${date.year}';
  }
}