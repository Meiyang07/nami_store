import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_text_styles.dart';
import '../../../models/product.dart';

class ProductDeliveryInfo
    extends StatelessWidget {
  final Product product;

  const ProductDeliveryInfo({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(
        18,
      ),
      decoration: BoxDecoration(
        color: darkMode
            ? AppColors.darkSurfaceSecondary
            : AppColors.gray50,
        borderRadius:
            BorderRadius.circular(
          12,
        ),
        border: Border.all(
          color: darkMode
              ? AppColors.darkDivider
              : AppColors.gray200,
        ),
      ),
      child: Column(
        children: [
          const _DeliveryRow(
            icon:
                Icons.local_shipping_outlined,
            title:
                'Free delivery above Rs. 2,000',
            subtitle:
                'Available on qualifying नाMI orders.',
          ),

          const Divider(
            height: 28,
          ),

          _DeliveryRow(
            icon:
                Icons.schedule_outlined,
            title: product
                    .shippingInformation
                    ?.trim()
                    .isNotEmpty ==
                true
                ? product.shippingInformation!
                : 'Delivery within 2–5 days',
            subtitle:
                'Delivery time may vary by location.',
          ),

          const Divider(
            height: 28,
          ),

          _DeliveryRow(
            icon:
                Icons.assignment_return_outlined,
            title: product
                    .returnPolicy
                    ?.trim()
                    .isNotEmpty ==
                true
                ? product.returnPolicy!
                : 'Easy returns',
            subtitle:
                'Return conditions apply.',
          ),

          if (product
                  .warrantyInformation
                  ?.trim()
                  .isNotEmpty ==
              true) ...[
            const Divider(
              height: 28,
            ),

            _DeliveryRow(
              icon:
                  Icons.verified_outlined,
              title:
                  product.warrantyInformation!,
              subtitle:
                  'Product warranty information.',
            ),
          ],
        ],
      ),
    );
  }
}

class _DeliveryRow
    extends StatelessWidget {
  final IconData icon;

  final String title;

  final String subtitle;

  const _DeliveryRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 22,
        ),

        const SizedBox(width: 13),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                    AppTextStyles.bodyMedium(
                  color: Theme.of(context)
                              .brightness ==
                          Brightness.dark
                      ? AppColors.white
                      : AppColors.black,
                ).copyWith(
                  fontWeight:
                      FontWeight.w600,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                subtitle,
                style:
                    AppTextStyles.bodySmall(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}