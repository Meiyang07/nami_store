import 'package:flutter/material.dart';

import '../../../config/app_constants.dart';
import '../../../models/product.dart';

class ProductDeliveryInfo extends StatelessWidget {
  final Product product;

  const ProductDeliveryInfo({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _row(
          context,
          Icons.local_shipping_outlined,
          'Delivery',
          product.shippingInformation?.trim().isNotEmpty == true
              ? product.shippingInformation!
              : 'Delivery information available at checkout.',
        ),
        const Divider(height: 28),
        _row(
          context,
          Icons.replay_outlined,
          'Returns',
          product.returnPolicy?.trim().isNotEmpty == true
              ? product.returnPolicy!
              : 'Return policy applies to eligible products.',
        ),
        if (product.warrantyInformation?.trim().isNotEmpty == true) ...[
          const Divider(height: 28),
          _row(
            context,
            Icons.verified_user_outlined,
            'Warranty',
            product.warrantyInformation!,
          ),
        ],
        const Divider(height: 28),
        _row(
          context,
          Icons.card_giftcard_outlined,
          'Free Delivery',
          'Orders over ${AppConstants.formatNpr(AppConstants.freeDeliveryThreshold)} qualify for free delivery.',
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 23),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
