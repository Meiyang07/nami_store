import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../models/product.dart';

class ProductReviews extends StatelessWidget {
  final Product product;

  const ProductReviews({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    if (product.reviews.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer Reviews',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 20),
        ...product.reviews.take(3).map(
          (review) {
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          review.reviewerName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 17,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 4),
                          Text(review.rating.toString()),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(review.comment),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
