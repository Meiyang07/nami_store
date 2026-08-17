import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_constants.dart';
import '../../../config/app_text_styles.dart';
import '../../../models/order.dart';

class OrderConfirmation
    extends StatelessWidget {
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
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(
          maxWidth: 620,
        ),
        child: Column(
          children: [
            Container(
              width: 84,
              height: 84,
              decoration:
                  const BoxDecoration(
                color:
                    Color(0xFFEAF7EF),
                shape:
                    BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                size: 42,
                color:
                    AppColors.success,
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            Text(
              'Order Confirmed!',
              textAlign:
                  TextAlign.center,
              style:
                  AppTextStyles
                      .displayMedium(),
            ),

            const SizedBox(
              height: 12,
            ),

            Text(
              'Thank you for shopping '
              'with NAMI.',
              textAlign:
                  TextAlign.center,
              style:
                  AppTextStyles
                      .bodyLarge(),
            ),

            const SizedBox(
              height: 30,
            ),

            Container(
              width:
                  double.infinity,
              padding:
                  const EdgeInsets.all(
                20,
              ),
              decoration:
                  BoxDecoration(
                borderRadius:
                    BorderRadius.circular(
                  12,
                ),
                border: Border.all(
                  color:
                      AppColors.gray200,
                ),
              ),
              child: Column(
                children: [
                  _row(
                    'Order ID',
                    order.id,
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  _row(
                    'Payment',
                    order.paymentMethod,
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  _row(
                    'Total',
                    AppConstants.formatNpr(
                      order.total,
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  _row(
                    'Status',
                    'Processing',
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 28,
            ),

            SizedBox(
              width:
                  double.infinity,
              child: FilledButton(
                onPressed:
                    onContinueShopping,
                child:
                    const Text(
                  'CONTINUE SHOPPING',
                ),
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            SizedBox(
              width:
                  double.infinity,
              child: OutlinedButton(
                onPressed:
                    onViewOrders,
                child:
                    const Text(
                  'VIEW ORDERS',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    String label,
    String value,
  ) {
    return Row(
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
            style:
                AppTextStyles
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
}