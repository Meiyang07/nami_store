import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_text_styles.dart';
import '../../../models/order.dart';

class OrderTrackingTimeline
    extends StatelessWidget {
  final OrderStatus status;

  const OrderTrackingTimeline({
    super.key,
    required this.status,
  });

  static const _trackingSteps = [
    OrderStatus.processing,
    OrderStatus.confirmed,
    OrderStatus.packed,
    OrderStatus.shipped,
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    if (status ==
        OrderStatus.cancelled) {
      return Container(
        padding:
            const EdgeInsets.all(
          18,
        ),
        decoration: BoxDecoration(
          color: const Color(
            0xFFFFEEEE,
          ),
          borderRadius:
              BorderRadius.circular(
            12,
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cancel_outlined,
              color:
                  AppColors.error,
            ),

            const SizedBox(
              width: 12,
            ),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order Cancelled',
                    style:
                        AppTextStyles.title(
                      color:
                          AppColors.error,
                    ),
                  ),

                  const SizedBox(
                    height: 4,
                  ),

                  Text(
                    'This order will not '
                    'continue through delivery.',
                    style:
                        AppTextStyles
                            .bodySmall(),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final currentIndex =
        _trackingSteps.indexOf(
      status,
    );

    return Column(
      children: [
        for (var i = 0;
            i < _trackingSteps.length;
            i++)
          _TimelineItem(
            status:
                _trackingSteps[i],
            completed:
                i < currentIndex,
            current:
                i == currentIndex,
            last:
                i ==
                    _trackingSteps
                            .length -
                        1,
          ),
      ],
    );
  }
}

class _TimelineItem
    extends StatelessWidget {
  final OrderStatus status;

  final bool completed;
  final bool current;
  final bool last;

  const _TimelineItem({
    required this.status,
    required this.completed,
    required this.current,
    required this.last,
  });

  @override
  Widget build(BuildContext context) {
    final active =
        completed || current;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment:
                      Alignment.center,
                  decoration:
                      BoxDecoration(
                    color: active
                        ? AppColors.black
                        : AppColors
                            .white,
                    shape:
                        BoxShape.circle,
                    border:
                        Border.all(
                      color: active
                          ? AppColors
                              .black
                          : AppColors
                              .gray300,
                    ),
                  ),
                  child: completed
                      ? const Icon(
                          Icons.check,
                          size: 15,
                          color:
                              AppColors
                                  .white,
                        )
                      : current
                          ? Container(
                              width: 8,
                              height: 8,
                              decoration:
                                  const BoxDecoration(
                                color:
                                    AppColors
                                        .white,
                                shape:
                                    BoxShape
                                        .circle,
                              ),
                            )
                          : null,
                ),

                if (!last)
                  Expanded(
                    child:
                        Container(
                      width: 1.5,
                      color: completed
                          ? AppColors
                              .black
                          : AppColors
                              .gray300,
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            child: Padding(
              padding:
                  const EdgeInsets.only(
                bottom: 30,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    status.label,
                    style:
                        AppTextStyles
                            .title()
                            .copyWith(
                      fontSize: 14,
                      fontWeight:
                          current
                              ? FontWeight
                                  .w700
                              : FontWeight
                                  .w500,
                    ),
                  ),

                  const SizedBox(
                    height: 3,
                  ),

                  Text(
                    _description(),
                    style:
                        AppTextStyles
                            .bodySmall(
                      color:
                          AppColors
                              .gray500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _description() {
    switch (status) {
      case OrderStatus.processing:
        return 'We received your order.';

      case OrderStatus.confirmed:
        return 'Your order has been confirmed.';

      case OrderStatus.packed:
        return 'Your products are being packed.';

      case OrderStatus.shipped:
        return 'Your order has left our facility.';

      case OrderStatus.outForDelivery:
        return 'Your order is on its way to you.';

      case OrderStatus.delivered:
        return 'Your order has been delivered.';

      case OrderStatus.cancelled:
        return '';
    }
  }
}