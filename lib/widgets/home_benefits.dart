import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_text_styles.dart';
import '../../../utils/responsive.dart';

class HomeBenefits
    extends StatelessWidget {
  const HomeBenefits({
    super.key,
  });

  static const _benefits = [
    _BenefitData(
      icon: Icons
          .local_shipping_outlined,
      title: 'Free Delivery',
      subtitle:
          'Free delivery on qualifying orders.',
    ),
    _BenefitData(
      icon: Icons
          .verified_user_outlined,
      title: 'Secure Checkout',
      subtitle:
          'Simple and protected checkout experience.',
    ),
    _BenefitData(
      icon: Icons
          .assignment_return_outlined,
      title: 'Easy Returns',
      subtitle:
          'Easy 7-day return support.',
    ),
    _BenefitData(
      icon: Icons
          .workspace_premium_outlined,
      title: 'Quality Products',
      subtitle:
          'Carefully selected premium essentials.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final columns =
        Responsive.value<int>(
      context: context,
      mobile: 2,
      tablet: 2,
      desktop: 4,
    );

    final aspectRatio =
        Responsive.value<double>(
      context: context,
      mobile: 0.92,
      tablet: 1.6,
      desktop: 1.22,
    );

    return GridView.builder(
      itemCount: _benefits.length,
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(),
      gridDelegate:
          SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio:
            aspectRatio,
      ),
      itemBuilder: (
        context,
        index,
      ) {
        return _BenefitCard(
          data: _benefits[index],
        );
      },
    );
  }
}

class _BenefitCard
    extends StatelessWidget {
  final _BenefitData data;

  const _BenefitCard({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Container(
      padding:
          const EdgeInsets.all(
        22,
      ),
      decoration: BoxDecoration(
        color: darkMode
            ? AppColors.darkSurface
            : AppColors.white,
        borderRadius:
            BorderRadius.circular(
          14,
        ),
        border: Border.all(
          color: darkMode
              ? AppColors.darkDivider
              : AppColors.gray200,
        ),
      ),
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: darkMode
                  ? AppColors
                      .darkSurfaceSecondary
                  : AppColors.gray100,
              borderRadius:
                  BorderRadius.circular(
                12,
              ),
            ),
            child: Icon(
              data.icon,
              size: 23,
              color: darkMode
                  ? AppColors.white
                  : AppColors.black,
            ),
          ),

          const SizedBox(height: 17),

          Text(
            data.title,
            style:
                AppTextStyles.title(
              color: darkMode
                  ? AppColors.white
                  : AppColors.black,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            data.subtitle,
            maxLines: 3,
            overflow:
                TextOverflow.ellipsis,
            style:
                AppTextStyles.bodySmall(
              color: darkMode
                  ? AppColors
                      .darkTextSecondary
                  : AppColors.gray600,
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitData {
  final IconData icon;

  final String title;

  final String subtitle;

  const _BenefitData({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}