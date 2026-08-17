import 'package:flutter/material.dart';

import '../../../config/app_constants.dart';
import '../../../models/order.dart';

class OrderConfirmation extends StatelessWidget {
  final Order order;
  final VoidCallback onContinueShopping;
  final VoidCallback onViewOrders;

  const OrderConfirmation({
    super.key,
    required this.order,
    required this.onContinueShopping,
    required this.onViewOrders,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const ValueKey('confirmation'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650),
        child: Column(
          children: [
            Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle_outline,
                size: 52,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Order Confirmed',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Text(
              'Thank you for shopping with NAMI.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 26),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  _row(context, 'Order ID', order.id),
                  const SizedBox(height: 12),
                  _row(context, 'Items', '${order.itemCount}'),
                  const SizedBox(height: 12),
                  _row(context, 'Payment', order.paymentMethod),
                  const SizedBox(height: 12),
                  _row(
                    context,
                    'Total',
                    AppConstants.formatNpr(order.total),
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onViewOrders,
                child: const Text('VIEW ORDERS'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onContinueShopping,
                child: const Text('CONTINUE SHOPPING'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    bool bold = false,
  }) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
