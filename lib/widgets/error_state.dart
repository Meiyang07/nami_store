import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import 'custom_button.dart';

class NamiErrorState
    extends StatelessWidget {
  final String title;

  final String message;

  final VoidCallback? onRetry;

  const NamiErrorState({
    super.key,
    this.title =
        'Something went wrong',
    required this.message,
    this.onRetry,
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
              const EdgeInsets.all(
            32,
          ),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration:
                    const BoxDecoration(
                  color:
                      Color(0xFFFFEEEE),
                  shape:
                      BoxShape.circle,
                ),
                child:
                    const Icon(
                  Icons
                      .error_outline,
                  color:
                      AppColors.error,
                  size: 34,
                ),
              ),

              const SizedBox(
                height: 20,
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
                height: 10,
              ),

              Text(
                message,
                textAlign:
                    TextAlign.center,
                style:
                    AppTextStyles
                        .bodyMedium(),
              ),

              if (onRetry != null) ...[
                const SizedBox(
                  height: 22,
                ),

                NamiButton(
                  label: 'Try Again',
                  icon: Icons.refresh,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}