import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_constants.dart';
import '../../../config/app_text_styles.dart';
import '../../../models/order.dart';
import 'order_status_badge.dart';

class OrderCard extends StatelessWidget {
  final Order order;

  final VoidCallback onViewDetails;

  final VoidCallback onReorder;

  final VoidCallback? onCancel;

  const OrderCard({
    super.key,
    required this.order,
    required this.onViewDetails,
    required this.onReorder,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Container(
      padding:
          const EdgeInsets.all(
        20,
      ),
      decoration: BoxDecoration(
        color: darkMode
            ? AppColors.darkSurface
            : AppColors.white,
        borderRadius:
            BorderRadius.circular(
          14,
        ),
        border: Border.all(
          color: darkMode
              ? AppColors.darkDivider
              : AppColors.gray200,
        ),
      ),
      child: Column(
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
                          AppTextStyles.title(),
                    ),

                    const SizedBox(
                      height: 5,
                    ),

                    Text(
                      _formatDate(
                        order.createdAt,
                      ),
                      style:
                          AppTextStyles
                              .bodySmall(),
                    ),
                  ],
                ),
              ),

              OrderStatusBadge(
                status:
                    order.status,
              ),
            ],
          ),

          const SizedBox(
            height: 18,
          ),

          const Divider(),

          const SizedBox(
            height: 16,
          ),

          Row(
            children: [
              _productPreview(),

              const SizedBox(
                width: 14,
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${order.itemCount} '
                      '${order.itemCount == 1 ? 'item' : 'items'}',
                      style:
                          AppTextStyles
                              .title(),
                    ),

                    const SizedBox(
                      height: 5,
                    ),

                    Text(
                      order.paymentMethod,
                      style:
                          AppTextStyles
                              .bodySmall(),
                    ),

                    if (order.estimatedDelivery !=
                            null &&
                        !order.isCancelled &&
                        !order.isDelivered) ...[
                      const SizedBox(
                        height: 5,
                      ),

                      Text(
                        'Estimated delivery: '
                        '${_formatDate(order.estimatedDelivery!)}',
                        style:
                            AppTextStyles
                                .bodySmall(),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(
                width: 14,
              ),

              Text(
                AppConstants.formatNpr(
                  order.total,
                ),
                style:
                    AppTextStyles.price(),
              ),
            ],
          ),

          const SizedBox(
            height: 20,
          ),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton(
                onPressed:
                    onViewDetails,
                child:
                    const Text(
                  'VIEW DETAILS',
                ),
              ),

              OutlinedButton.icon(
                onPressed:
                    onReorder,
                icon: const Icon(
                  Icons.refresh,
                  size: 17,
                ),
                label:
                    const Text(
                  'REORDER',
                ),
              ),

              if (onCancel != null)
                TextButton(
                  onPressed:
                      onCancel,
                  child:
                      const Text(
                    'Cancel Order',
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _productPreview() {
    if (order.items.isEmpty) {
      return Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: AppColors.gray100,
          borderRadius:
              BorderRadius.circular(
            9,
          ),
        ),
        child: const Icon(
          Icons.inventory_2_outlined,
        ),
      );
    }

    final image =
        order.items.first.product.thumbnail;

    return ClipRRect(
      borderRadius:
          BorderRadius.circular(
        9,
      ),
      child: SizedBox(
        width: 72,
        height: 72,
        child:
            CachedNetworkImage(
          imageUrl: image,
          fit: BoxFit.cover,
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
                Icons.image_outlined,
              ),
            );
          },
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