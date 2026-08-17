import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_text_styles.dart';
import '../../../utils/responsive.dart';

class HomePromoBanner
    extends StatelessWidget {
  final VoidCallback onShopPressed;

  const HomePromoBanner({
    super.key,
    required this.onShopPressed,
  });

  static const String _imageUrl =
      'https://images.unsplash.com/'
      'photo-1490481651871-ab68de25d43d'
      '?auto=format&fit=crop&w=1800&q=85';

  @override
  Widget build(BuildContext context) {
    return Container(
      height:
          Responsive.value<double>(
        context: context,
        mobile: 310,
        tablet: 340,
        desktop: 380,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.black,
        borderRadius:
            BorderRadius.circular(
          18,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CachedNetworkImage(
            imageUrl: _imageUrl,
            fit: BoxFit.cover,
            alignment:
                Alignment.center,
            errorWidget: (
              context,
              url,
              error,
            ) {
              return Container(
                color:
                    AppColors.gray900,
              );
            },
          ),

          const DecoratedBox(
            decoration: BoxDecoration(
              gradient:
                  LinearGradient(
                begin:
                    Alignment.centerLeft,
                end:
                    Alignment.centerRight,
                colors: [
                  Color(
                    0xE8000000,
                  ),
                  Color(
                    0x99000000,
                  ),
                  Color(
                    0x33000000,
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding:
                EdgeInsets.all(
              Responsive.value<double>(
                context: context,
                mobile: 26,
                tablet: 38,
                desktop: 52,
              ),
            ),
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'NEW DROP',
                  style: TextStyle(
                    color:
                        AppColors.white,
                    fontSize: 12,
                    fontWeight:
                        FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),

                const SizedBox(
                  height: 14,
                ),

                Text(
                  'UP TO 30% OFF',
                  style:
                      AppTextStyles
                          .displayMedium(
                    color:
                        AppColors.white,
                  ).copyWith(
                    fontSize:
                        Responsive
                                .isMobile(
                          context,
                        )
                            ? 34
                            : 48,
                  ),
                ),

                const SizedBox(
                  height: 8,
                ),

                Text(
                  'LIMITED COLLECTION',
                  style:
                      AppTextStyles
                          .bodyLarge(
                    color:
                        AppColors.gray200,
                  ),
                ),

                const SizedBox(
                  height: 24,
                ),

                FilledButton.icon(
                  onPressed:
                      onShopPressed,
                  style:
                      FilledButton.styleFrom(
                    backgroundColor:
                        AppColors.white,
                    foregroundColor:
                        AppColors.black,
                  ),
                  label:
                      const Text(
                    'SHOP NOW',
                  ),
                  iconAlignment:
                      IconAlignment.end,
                  icon: const Icon(
                    Icons.arrow_forward,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}