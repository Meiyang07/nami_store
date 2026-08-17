import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_constants.dart';
import '../../../config/app_text_styles.dart';
import '../../../utils/responsive.dart';

class HomeHero extends StatelessWidget {
  final VoidCallback onShopNow;

  final VoidCallback onExplore;

  const HomeHero({
    super.key,
    required this.onShopNow,
    required this.onExplore,
  });

  static const String _heroImage =
      'https://images.unsplash.com/'
      'photo-1523381210434-271e8be1f52b'
      '?auto=format&fit=crop&w=1800&q=85';

  @override
  Widget build(BuildContext context) {
    final height =
        Responsive.value<double>(
      context: context,
      mobile: 520,
      tablet: 570,
      desktop: 630,
    );

    final horizontalPadding =
        Responsive.value<double>(
      context: context,
      mobile: 24,
      tablet: 48,
      desktop: 72,
    );

    return Semantics(
      label:
          'नाMI fashion collection hero banner',
      child: Container(
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.gray800,
          borderRadius:
              BorderRadius.circular(
            Responsive.isMobile(context)
                ? 0
                : 18,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: _heroImage,
              fit: BoxFit.cover,
              alignment:
                  Alignment.center,
              placeholder: (
                context,
                url,
              ) {
                return Container(
                  color:
                      AppColors.gray800,
                );
              },
              errorWidget: (
                context,
                url,
                error,
              ) {
                return Container(
                  color:
                      AppColors.gray800,
                  alignment:
                      Alignment.center,
                  child: const Icon(
                    Icons
                        .image_outlined,
                    color:
                        AppColors.gray400,
                    size: 70,
                  ),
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
                      0xD9000000,
                    ),
                    Color(
                      0x85000000,
                    ),
                    Color(
                      0x22000000,
                    ),
                  ],
                  stops: [
                    0,
                    0.52,
                    1,
                  ],
                ),
              ),
            ),

            Align(
              alignment:
                  Alignment.centerLeft,
              child: Padding(
                padding:
                    EdgeInsets.symmetric(
                  horizontal:
                      horizontalPadding,
                  vertical: 48,
                ),
                child:
                    ConstrainedBox(
                  constraints:
                      const BoxConstraints(
                    maxWidth: 650,
                  ),
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .center,
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      Container(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration:
                            BoxDecoration(
                          color: AppColors
                              .white
                              .withValues(
                            alpha: 0.14,
                          ),
                          borderRadius:
                              BorderRadius
                                  .circular(
                            30,
                          ),
                          border:
                              Border.all(
                            color: AppColors
                                .white
                                .withValues(
                              alpha: 0.25,
                            ),
                          ),
                        ),
                        child:
                            const Text(
                          'नाMI • NEW SEASON',
                          style:
                              TextStyle(
                            color:
                                AppColors
                                    .white,
                            fontSize: 11,
                            fontWeight:
                                FontWeight
                                    .w700,
                            letterSpacing:
                                1.4,
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 22,
                      ),

                      Text(
                        AppConstants
                            .tagline,
                        style:
                            AppTextStyles
                                .heroTitle(
                          color:
                              AppColors
                                  .white,
                        ).copyWith(
                          fontSize:
                              Responsive
                                  .heroTitleSize(
                            context,
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 20,
                      ),

                      Text(
                        'Modern essentials '
                        'designed for everyday '
                        'expression.',
                        style:
                            AppTextStyles
                                .bodyLarge(
                          color:
                              AppColors
                                  .gray200,
                        ).copyWith(
                          fontSize:
                              Responsive
                                  .isMobile(
                            context,
                          )
                                  ? 15
                                  : 17,
                        ),
                      ),

                      const SizedBox(
                        height: 32,
                      ),

                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          FilledButton(
                            onPressed:
                                onShopNow,
                            style:
                                FilledButton
                                    .styleFrom(
                              backgroundColor:
                                  AppColors
                                      .white,
                              foregroundColor:
                                  AppColors
                                      .black,
                              padding:
                                  const EdgeInsets
                                      .symmetric(
                                horizontal:
                                    28,
                                vertical:
                                    17,
                              ),
                            ),
                            child:
                                const Text(
                              'SHOP NOW',
                            ),
                          ),

                          OutlinedButton(
                            onPressed:
                                onExplore,
                            style:
                                OutlinedButton
                                    .styleFrom(
                              foregroundColor:
                                  AppColors
                                      .white,
                              side:
                                  const BorderSide(
                                color:
                                    AppColors
                                        .white,
                              ),
                              padding:
                                  const EdgeInsets
                                      .symmetric(
                                horizontal:
                                    28,
                                vertical:
                                    17,
                              ),
                            ),
                            child:
                                const Text(
                              'EXPLORE COLLECTION',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Positioned(
              bottom: 24,
              right: 28,
              child: Text(
                'नाMI / 2026',
                style:
                    AppTextStyles.label(
                  color: AppColors.white
                      .withValues(
                    alpha: 0.72,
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