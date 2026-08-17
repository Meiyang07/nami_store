import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_constants.dart';
import '../../../config/app_text_styles.dart';
import '../../../config/routes.dart';
import '../../../utils/responsive.dart';

class AuthShell extends StatelessWidget {
  final String title;

  final String subtitle;

  final Widget child;

  const AuthShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (Responsive.isDesktop(
              context,
            ))
              Expanded(
                child: Container(
                  color: AppColors.black,
                  padding:
                      const EdgeInsets.all(
                    60,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.of(context)
                              .pushNamedAndRemoveUntil(
                            AppRoutes.home,
                            (route) => false,
                          );
                        },
                        child: Image.asset(
                          'assets/images/nami_logo.png',
                          height: 55,
                          fit: BoxFit.contain,
                          color: AppColors.white,
                          colorBlendMode: BlendMode.srcIn,
                        ),
                      ),

                      const Spacer(),

                      Text(
                        AppConstants.tagline,
                        style:
                            AppTextStyles
                                .displayLarge(
                          color:
                              AppColors.white,
                        ),
                      ),

                      const SizedBox(
                        height: 20,
                      ),

                      Text(
                        'Premium essentials '
                        'for everyday expression.',
                        style:
                            AppTextStyles
                                .bodyLarge(
                          color:
                              AppColors.gray300,
                        ),
                      ),

                      const Spacer(),

                      Image.asset(
                        'assets/images/nami_logo.png',
                        height: 38,
                        fit: BoxFit.contain,
                        color: AppColors.gray500,
                        colorBlendMode: BlendMode.srcIn,
                      ),
                    ],
                  ),
                ),
              ),

            Expanded(
              child:
                  SingleChildScrollView(
                padding:
                    EdgeInsets.symmetric(
                  horizontal:
                      Responsive.value<double>(
                    context: context,
                    mobile: 22,
                    tablet: 70,
                    desktop: 80,
                  ),
                  vertical: 40,
                ),
                child: Center(
                  child:
                      ConstrainedBox(
                    constraints:
                        const BoxConstraints(
                      maxWidth: 470,
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .stretch,
                      children: [
                        if (!Responsive
                            .isDesktop(
                          context,
                        )) ...[
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  Navigator.of(
                                    context,
                                  ).pushNamedAndRemoveUntil(
                                    AppRoutes.home,
                                    (route) => false,
                                  );
                                },
                                child: Image.asset(
                                  'assets/images/nami_logo.png',
                                  height: 55,
                                  fit: BoxFit.contain,
                                ),
                              ),

                              const Spacer(),

                              IconButton(
                                tooltip: 'Close',
                                onPressed: () {
                                  Navigator.of(
                                    context,
                                  ).pushNamedAndRemoveUntil(
                                    AppRoutes.home,
                                    (route) => false,
                                  );
                                },
                                icon: const Icon(
                                  Icons.close,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 50,
                          ),
                        ],

                        Text(
                          title,
                          style:
                              AppTextStyles
                                  .headingLarge(
                            color: darkMode
                                ? AppColors.white
                                : AppColors.black,
                          ),
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                        Text(
                          subtitle,
                          style:
                              AppTextStyles
                                  .bodyMedium(
                            color: darkMode
                                ? AppColors
                                    .darkTextSecondary
                                : AppColors
                                    .gray600,
                          ),
                        ),

                        const SizedBox(
                          height: 34,
                        ),

                        child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}