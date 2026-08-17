import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import 'custom_button.dart';

class NamiEmptyState
    extends StatelessWidget {
  final IconData icon;

  final String title;

  final String message;

  final String? actionLabel;

  final VoidCallback? onAction;

  const NamiEmptyState({
    super.key,
    this.icon =
        Icons.inventory_2_outlined,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(
          maxWidth: 480,
        ),
        child: Padding(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 48,
          ),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration:
                    const BoxDecoration(
                  color:
                      AppColors.gray100,
                  shape:
                      BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 34,
                  color:
                      AppColors.gray600,
                ),
              ),

              const SizedBox(
                height: 22,
              ),

              Text(
                title,
                textAlign:
                    TextAlign.center,
                style:
                    AppTextStyles
                        .headingSmall(),
              ),

              const SizedBox(
                height: 9,
              ),

              Text(
                message,
                textAlign:
                    TextAlign.center,
                style:
                    AppTextStyles
                        .bodyMedium(),
              ),

              if (actionLabel !=
                      null &&
                  onAction !=
                      null) ...[
                const SizedBox(
                  height: 24,
                ),

                NamiButton(
                  label:
                      actionLabel!,
                  onPressed:
                      onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}