import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_constants.dart';
import '../../../config/app_text_styles.dart';

class AuthShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;
  final bool showBackButton;

  const AuthShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      body: SafeArea(
        child: wide
            ? Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Container(
                      color: AppColors.black,
                      padding: const EdgeInsets.all(48),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(
                            'assets/images/nami_logo.png',
                            height: 60,
                            fit: BoxFit.contain,
                            color: AppColors.white,
                            colorBlendMode: BlendMode.srcIn,
                          ),
                          const Spacer(),
                          Text(
                            AppConstants.tagline,
                            style: AppTextStyles.displayMedium(
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Premium fashion. Simple shopping.',
                            style: AppTextStyles.bodyLarge(
                              color: AppColors.gray300,
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: _formSide(context),
                  ),
                ],
              )
            : _formSide(context),
      ),
    );
  }

  Widget _formSide(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 26,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showBackButton)
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back),
                  tooltip: 'Back',
                ),
              const SizedBox(height: 18),
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 28),
              child,
              if (footer != null) ...[
                const SizedBox(height: 22),
                footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
