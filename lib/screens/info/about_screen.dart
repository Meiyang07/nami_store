import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_text_styles.dart';
import '../../config/routes.dart';
import 'widgets/public_page_shell.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return PublicPageShell(
      currentRoute:
          AppRoutes.about,
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          _breadcrumb(),

          const SizedBox(
            height: 30,
          ),

          ConstrainedBox(
            constraints:
                const BoxConstraints(
              maxWidth: 850,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'About NAMI',
                  style:
                      AppTextStyles.displayLarge(
                    color: _primary(
                      context,
                    ),
                  ),
                ),

                const SizedBox(
                  height: 18,
                ),

                Text(
                  AppConstants.tagline,
                  style:
                      AppTextStyles.headingMedium(
                    color:
                        AppColors.taupe,
                  ),
                ),

                const SizedBox(
                  height: 28,
                ),

                Text(
                  'नाMI is built around clean, '
                  'modern fashion and products '
                  'that let people express their '
                  'own style without unnecessary '
                  'complexity.',
                  style:
                      AppTextStyles.bodyLarge(),
                ),
              ],
            ),
          ),

          const SizedBox(
            height: 55,
          ),

          _section(
            context,
            number: '01',
            title:
                'Our Approach',
            text:
                'We focus on thoughtful design, '
                'comfortable everyday pieces and '
                'a clean shopping experience. '
                'The goal is simple: make finding '
                'something you genuinely want to '
                'wear feel effortless.',
          ),

          _section(
            context,
            number: '02',
            title:
                'Quality First',
            text:
                'Every collection is presented '
                'with clear product information, '
                'pricing, availability and '
                'delivery details so customers '
                'can make confident decisions.',
          ),

          _section(
            context,
            number: '03',
            title:
                'Wear Your Story',
            text:
                'Style is personal. NAMI is '
                'designed around that idea — '
                'giving each product enough '
                'character to stand out while '
                'remaining versatile enough to '
                'become part of your own story.',
          ),

          const SizedBox(
            height: 30,
          ),

          Container(
            width:
                double.infinity,
            padding:
                const EdgeInsets.all(
              30,
            ),
            decoration:
                BoxDecoration(
              color: Theme.of(context)
                          .brightness ==
                      Brightness.dark
                  ? AppColors.darkSurface
                  : AppColors.gray50,
              borderRadius:
                  BorderRadius.circular(
                16,
              ),
            ),
            child: Wrap(
              spacing: 50,
              runSpacing: 25,
              children: const [
                _Value(
                  icon:
                      Icons.checkroom_outlined,
                  title:
                      'Modern Style',
                ),
                _Value(
                  icon:
                      Icons.verified_outlined,
                  title:
                      'Quality Focus',
                ),
                _Value(
                  icon:
                      Icons.local_shipping_outlined,
                  title:
                      'Nepal Delivery',
                ),
                _Value(
                  icon:
                      Icons.favorite_border,
                  title:
                      'Customer First',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _breadcrumb() {
    return Text(
      'HOME  /  ABOUT',
      style:
          AppTextStyles.label(
        color:
            AppColors.gray500,
      ),
    );
  }

  Widget _section(
    BuildContext context, {
    required String number,
    required String title,
    required String text,
  }) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 40,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 55,
            child: Text(
              number,
              style:
                  AppTextStyles.label(
                color:
                    AppColors.gray400,
              ),
            ),
          ),

          Expanded(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(
                maxWidth: 800,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style:
                        AppTextStyles.headingMedium(
                      color:
                          _primary(
                        context,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  Text(
                    text,
                    style:
                        AppTextStyles.bodyLarge(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _primary(
    BuildContext context,
  ) {
    return Theme.of(context)
                .brightness ==
            Brightness.dark
        ? AppColors.white
        : AppColors.black;
  }
}

class _Value extends StatelessWidget {
  final IconData icon;
  final String title;

  const _Value({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Row(
        children: [
          Icon(
            icon,
            size: 24,
          ),

          const SizedBox(
            width: 10,
          ),

          Expanded(
            child: Text(
              title,
              style:
                  AppTextStyles.title(),
            ),
          ),
        ],
      ),
    );
  }
}