import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../models/order.dart';

class OrderTrackingTimeline extends StatelessWidget {
  final OrderStatus status;

  const OrderTrackingTimeline({
    super.key,
    required this.status,
  });

  static const _steps = [
    OrderStatus.processing,
    OrderStatus.confirmed,
    OrderStatus.packed,
    OrderStatus.shipped,
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    if (status == OrderStatus.cancelled) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          children: [
            Icon(Icons.cancel_outlined, color: AppColors.error),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'This order has been cancelled.',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    }

    final current = _steps.indexOf(status);

    return Column(
      children: List.generate(
        _steps.length,
        (index) {
          final completed = index < current;
          final active = index == current;
          final last = index == _steps.length - 1;

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 34,
                  child: Column(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: completed || active
                              ? Theme.of(context).colorScheme.primary
                              : Colors.transparent,
                          border: Border.all(
                            color: completed || active
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).dividerColor,
                          ),
                        ),
                        child: completed
                            ? Icon(
                                Icons.check,
                                size: 15,
                                color: Theme.of(context).colorScheme.onPrimary,
                              )
                            : active
                                ? Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onPrimary,
                                    ),
                                  )
                                : null,
                      ),
                      if (!last)
                        Expanded(
                          child: Container(
                            width: 1.5,
                            color: completed
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).dividerColor,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _steps[index].label,
                          style: TextStyle(
                            fontWeight:
                                active ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _description(_steps[index]),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _description(OrderStatus value) {
    switch (value) {
      case OrderStatus.processing:
        return 'We received your order.';
      case OrderStatus.confirmed:
        return 'Your order has been confirmed.';
      case OrderStatus.packed:
        return 'Your products are being packed.';
      case OrderStatus.shipped:
        return 'Your order has left our facility.';
      case OrderStatus.outForDelivery:
        return 'Your order is on the way to you.';
      case OrderStatus.delivered:
        return 'Your order has been delivered.';
      case OrderStatus.cancelled:
        return 'Order cancelled.';
    }
  }
}
