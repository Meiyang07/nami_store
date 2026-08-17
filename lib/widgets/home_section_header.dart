import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_text_styles.dart';

class HomeSectionHeader
    extends StatelessWidget {
  final String title;
  final String? subtitle;

  final String? actionLabel;
  final VoidCallback? onAction;

  const HomeSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                    AppTextStyles.headingLarge(
                  color: darkMode
                      ? AppColors.white
                      : AppColors.black,
                ),
              ),

              if (subtitle != null) ...[
                const SizedBox(height: 8),

                Text(
                  subtitle!,
                  style:
                      AppTextStyles.bodyMedium(
                    color: darkMode
                        ? AppColors
                            .darkTextSecondary
                        : AppColors.gray600,
                  ),
                ),
              ],
            ],
          ),
        ),

        if (actionLabel != null &&
            onAction != null) ...[
          const SizedBox(width: 16),

          TextButton.icon(
            onPressed: onAction,
            label: Text(
              actionLabel!,
            ),
            iconAlignment:
                IconAlignment.end,
            icon: const Icon(
              Icons.arrow_forward,
              size: 17,
            ),
          ),
        ],
      ],
    );
  }
}