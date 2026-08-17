import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_constants.dart';
import '../../../services/cart_service.dart';
import 'promo_code_field.dart';

class CartSummaryCard extends StatelessWidget {
  final int itemCount;
  final CartSummary summary;
  final String? promoCode;
  final bool hasUnavailableItems;
  final Future<bool> Function(String code) onApplyPromo;
  final Future<void> Function() onRemovePromo;
  final VoidCallback onCheckout;

  const CartSummaryCard({
    super.key,
    required this.itemCount,
    required this.summary,
    required this.promoCode,
    required this.hasUnavailableItems,
    required this.onApplyPromo,
    required this.onRemovePromo,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: dark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: dark ? AppColors.darkDivider : AppColors.gray200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          PromoCodeField(
            appliedCode: promoCode,
            onApply: onApplyPromo,
            onRemove: onRemovePromo,
          ),
          const SizedBox(height: 20),
          _row(context, 'Items', '$itemCount'),
          const SizedBox(height: 11),
          _row(
            context,
            'Subtotal',
            AppConstants.formatNpr(summary.subtotal),
          ),
          const SizedBox(height: 11),
          _row(
            context,
            'Discount',
            summary.discount > 0
                ? '-${AppConstants.formatNpr(summary.discount)}'
                : AppConstants.formatNpr(0),
            valueColor:
                summary.discount > 0 ? AppColors.success : null,
          ),
          const SizedBox(height: 11),
          _row(
            context,
            'Delivery',
            summary.deliveryFee == 0
                ? 'FREE'
                : AppConstants.formatNpr(summary.deliveryFee),
            valueColor:
                summary.deliveryFee == 0 ? AppColors.success : null,
          ),
          const SizedBox(height: 11),
          _row(
            context,
            'Tax',
            AppConstants.formatNpr(summary.tax),
          ),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 18),
          _row(
            context,
            'Total',
            AppConstants.formatNpr(summary.total),
            bold: true,
          ),
          if (hasUnavailableItems) ...[
            const SizedBox(height: 16),
            Text(
              'Remove unavailable items before checkout.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: hasUnavailableItems ? null : onCheckout,
              child: const Text('PROCEED TO CHECKOUT'),
            ),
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
    Color? valueColor,
  }) {
    final baseStyle = bold
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: baseStyle?.copyWith(
              fontWeight: bold ? FontWeight.w700 : null,
            ),
          ),
        ),
        Text(
          value,
          style: baseStyle?.copyWith(
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
