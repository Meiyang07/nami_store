import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_text_styles.dart';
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
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Customer Reviews',
              style:
                  AppTextStyles.headingLarge(),
            ),

            const Spacer(),

            Text(
              '${product.reviews.length} reviews',
              style:
                  AppTextStyles.bodyMedium(),
            ),
          ],
        ),

        const SizedBox(height: 22),

        ...product.reviews
            .take(3)
            .map(
              (review) {
                return Padding(
                  padding:
                      const EdgeInsets.only(
                    bottom: 14,
                  ),
                  child: _ReviewCard(
                    review: review,
                  ),
                );
              },
            ),
      ],
    );
  }
}

class _ReviewCard
    extends StatelessWidget {
  final ProductReview review;

  const _ReviewCard({
    required this.review,
  });

  @override
  Widget build(BuildContext context) {
    final darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(
        18,
      ),
      decoration: BoxDecoration(
        color: darkMode
            ? AppColors.darkSurface
            : AppColors.white,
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
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.reviewerName,
                  style:
                      AppTextStyles.title(
                    color: darkMode
                        ? AppColors.white
                        : AppColors.black,
                  ).copyWith(
                    fontSize: 14,
                  ),
                ),
              ),

              if (review.date != null)
                Text(
                  _formatDate(
                    review.date!,
                  ),
                  style:
                      AppTextStyles.bodySmall(),
                ),
            ],
          ),

          const SizedBox(height: 9),

          Row(
            children:
                List.generate(
              5,
              (index) {
                return Icon(
                  index < review.rating
                      ? Icons.star
                      : Icons.star_border,
                  color:
                      AppColors.warning,
                  size: 17,
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          Text(
            review.comment,
            style:
                AppTextStyles.bodyMedium(),
          ),
        ],
      ),
    );
  }

  String _formatDate(
    DateTime date,
  ) {
    final month =
        date.month
            .toString()
            .padLeft(
              2,
              '0',
            );

    final day =
        date.day
            .toString()
            .padLeft(
              2,
              '0',
            );

    return '${date.year}-$month-$day';
  }
}