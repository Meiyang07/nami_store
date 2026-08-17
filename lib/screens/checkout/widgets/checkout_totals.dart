import 'package:flutter/material.dart';

import '../../../config/app_constants.dart';
import '../../../services/cart_service.dart';

class CheckoutTotals extends StatelessWidget {
  final CartSummary summary;

  const CheckoutTotals({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _row(
            context,
            'Subtotal',
            AppConstants.formatNpr(summary.subtotal),
          ),
          const SizedBox(height: 10),
          _row(
            context,
            'Discount',
            summary.discount > 0
                ? '-${AppConstants.formatNpr(summary.discount)}'
                : AppConstants.formatNpr(0),
            color: summary.discount > 0 ? Colors.green : null,
          ),
          const SizedBox(height: 10),
          _row(
            context,
            'Delivery',
            summary.deliveryFee == 0
                ? 'FREE'
                : AppConstants.formatNpr(summary.deliveryFee),
            color: summary.deliveryFee == 0 ? Colors.green : null,
          ),
          const SizedBox(height: 10),
          _row(
            context,
            'Tax',
            AppConstants.formatNpr(summary.tax),
          ),
          const SizedBox(height: 15),
          const Divider(),
          const SizedBox(height: 15),
          _row(
            context,
            'Grand Total',
            AppConstants.formatNpr(summary.total),
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    bool bold = false,
    Color? color,
  }) {
    final style = (bold
            ? Theme.of(context).textTheme.titleMedium
            : Theme.of(context).textTheme.bodyMedium)
        ?.copyWith(
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
    );

    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(
          value,
          style: style?.copyWith(color: color),
        ),
      ],
    );
  }
}
