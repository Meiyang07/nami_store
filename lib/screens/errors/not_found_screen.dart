import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/routes.dart';

class NotFoundScreen
    extends StatelessWidget {
  final String? routeName;

  const NotFoundScreen({
    super.key,
    this.routeName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding:
                const EdgeInsets.all(
              24,
            ),
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                Text(
                  '404',
                  style:
                      AppTextStyles
                          .displayLarge(),
                ),

                const SizedBox(height: 12),

                Text(
                  'Page Not Found',
                  textAlign:
                      TextAlign.center,
                  style:
                      AppTextStyles
                          .headingMedium(),
                ),

                const SizedBox(height: 12),

                Text(
                  routeName == null
                      ? 'The page you requested '
                          'could not be found.'
                      : 'The route "$routeName" '
                          'is not available yet.',
                  textAlign:
                      TextAlign.center,
                  style:
                      AppTextStyles
                          .bodyMedium(),
                ),

                const SizedBox(height: 28),

                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context)
                        .pushNamedAndRemoveUntil(
                      AppRoutes.home,
                      (route) => false,
                    );
                  },
                  icon: const Icon(
                    Icons.home_outlined,
                  ),
                  label:
                      const Text(
                    'Back to Home',
                  ),
                ),

                const SizedBox(height: 20),

                Image.asset(
                  'assets/images/nami_logo.png',
                  height: 42,
                  fit: BoxFit.contain,
                  color: AppColors.gray400,
                  colorBlendMode: BlendMode.srcIn,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}