import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_text_styles.dart';

class HomeCollectionCard
    extends StatefulWidget {
  final String title;

  final String subtitle;

  final String imageUrl;

  final VoidCallback onTap;

  const HomeCollectionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  State<HomeCollectionCard>
      createState() =>
          _HomeCollectionCardState();
}

class _HomeCollectionCardState
    extends State<HomeCollectionCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor:
          SystemMouseCursors.click,
      onEnter: (_) {
        setState(() {
          _hovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _hovered = false;
        });
      },
      child: AnimatedScale(
        duration:
            const Duration(
          milliseconds: 200,
        ),
        scale:
            _hovered ? 1.015 : 1,
        child: Material(
          color:
              AppColors.gray800,
          borderRadius:
              BorderRadius.circular(
            16,
          ),
          clipBehavior:
              Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedScale(
                  scale: _hovered
                      ? 1.06
                      : 1,
                  duration:
                      const Duration(
                    milliseconds:
                        350,
                  ),
                  child:
                      CachedNetworkImage(
                    imageUrl:
                        widget.imageUrl,
                    fit: BoxFit.cover,
                    errorWidget: (
                      context,
                      url,
                      error,
                    ) {
                      return Container(
                        color: AppColors
                            .gray800,
                      );
                    },
                  ),
                ),

                const DecoratedBox(
                  decoration:
                      BoxDecoration(
                    gradient:
                        LinearGradient(
                      begin:
                          Alignment.topCenter,
                      end:
                          Alignment
                              .bottomCenter,
                      colors: [
                        Colors
                            .transparent,
                        Color(
                          0xD9000000,
                        ),
                      ],
                      stops: [
                        0.35,
                        1,
                      ],
                    ),
                  ),
                ),

                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 20,
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      Text(
                        widget.title,
                        style:
                            AppTextStyles
                                .headingSmall(
                          color:
                              AppColors
                                  .white,
                        ),
                      ),

                      const SizedBox(
                        height: 6,
                      ),

                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget
                                  .subtitle,
                              maxLines: 2,
                              overflow:
                                  TextOverflow
                                      .ellipsis,
                              style:
                                  AppTextStyles
                                      .bodySmall(
                                color:
                                    AppColors
                                        .gray300,
                              ),
                            ),
                          ),

                          const SizedBox(
                            width: 10,
                          ),

                          AnimatedSlide(
                            duration:
                                const Duration(
                              milliseconds:
                                  180,
                            ),
                            offset: _hovered
                                ? const Offset(
                                    0.12,
                                    0,
                                  )
                                : Offset.zero,
                            child:
                                const Icon(
                              Icons
                                  .arrow_forward,
                              color:
                                  AppColors
                                      .white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}