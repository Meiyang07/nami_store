import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../models/category.dart';

class CategoryCard
    extends StatefulWidget {
  final Category category;

  final String? imageUrl;

  final VoidCallback? onTap;

  const CategoryCard({
    super.key,
    required this.category,
    this.imageUrl,
    this.onTap,
  });

  @override
  State<CategoryCard>
      createState() =>
          _CategoryCardState();
}

class _CategoryCardState
    extends State<CategoryCard> {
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
        scale:
            _hovered ? 1.015 : 1,
        duration:
            const Duration(
          milliseconds: 180,
        ),
        child: Material(
          color:
              AppColors.gray100,
          borderRadius:
              BorderRadius.circular(
            14,
          ),
          clipBehavior:
              Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildBackground(),

                const DecoratedBox(
                  decoration:
                      BoxDecoration(
                    gradient:
                        LinearGradient(
                      begin:
                          Alignment.topCenter,
                      end: Alignment
                          .bottomCenter,
                      colors: [
                        Colors
                            .transparent,
                        Color(
                          0xB3000000,
                        ),
                      ],
                      stops: [
                        0.45,
                        1,
                      ],
                    ),
                  ),
                ),

                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 18,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget
                              .category
                              .name,
                          maxLines: 2,
                          overflow:
                              TextOverflow
                                  .ellipsis,
                          style:
                              const TextStyle(
                            color:
                                AppColors
                                    .white,
                            fontSize: 20,
                            fontWeight:
                                FontWeight
                                    .w700,
                          ),
                        ),
                      ),

                      const SizedBox(
                        width: 8,
                      ),

                      const Icon(
                        Icons
                            .arrow_forward,
                        color:
                            AppColors.white,
                        size: 20,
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

  Widget _buildBackground() {
    final image = widget.imageUrl;

    if (image == null ||
        image.trim().isEmpty) {
      return Container(
        color: AppColors.gray700,
        alignment:
            Alignment.center,
        child: Icon(
          _categoryIcon(
            widget.category.slug,
          ),
          size: 60,
          color: AppColors.white
              .withValues(
            alpha: 0.65,
          ),
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: image,
      fit: BoxFit.cover,
      placeholder: (
        context,
        url,
      ) {
        return Container(
          color:
              AppColors.gray200,
        );
      },
      errorWidget: (
        context,
        url,
        error,
      ) {
        return Container(
          color:
              AppColors.gray700,
          alignment:
              Alignment.center,
          child: const Icon(
            Icons
                .image_outlined,
            color:
                AppColors.white,
            size: 50,
          ),
        );
      },
    );
  }

  IconData _categoryIcon(
    String slug,
  ) {
    final value =
        slug.toLowerCase();

    if (value.contains(
          'shoe',
        ) ||
        value.contains(
          'sneaker',
        )) {
      return Icons
          .directions_run_outlined;
    }

    if (value.contains(
          'beauty',
        ) ||
        value.contains(
          'fragrance',
        )) {
      return Icons
          .spa_outlined;
    }

    if (value.contains(
          'watch',
        )) {
      return Icons
          .watch_outlined;
    }

    if (value.contains(
          'bag',
        )) {
      return Icons
          .shopping_bag_outlined;
    }

    if (value.contains(
          'shirt',
        ) ||
        value.contains(
          'dress',
        ) ||
        value.contains(
          'top',
        )) {
      return Icons
          .checkroom_outlined;
    }

    return Icons
        .category_outlined;
  }
}