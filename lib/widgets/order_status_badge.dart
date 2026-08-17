import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_text_styles.dart';
import '../../../models/order.dart';

class OrderStatusBadge
    extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusBadge({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        _statusColor();

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(
          alpha: 0.10,
        ),
        borderRadius:
            BorderRadius.circular(
          30,
        ),
      ),
      child: Text(
        status.label,
        style:
            AppTextStyles.label(
          color: color,
        ),
      ),
    );
  }

  Color _statusColor() {
    switch (status) {
      case OrderStatus.processing:
        return AppColors.warning;

      case OrderStatus.confirmed:
        return AppColors.info;

      case OrderStatus.packed:
        return const Color(
          0xFF795548,
        );

      case OrderStatus.shipped:
        return const Color(
          0xFF6750A4,
        );

      case OrderStatus.outForDelivery:
        return const Color(
          0xFF00695C,
        );

      case OrderStatus.delivered:
        return AppColors.success;

      case OrderStatus.cancelled:
        return AppColors.error;
    }
  }
}