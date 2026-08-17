import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import 'responsive_layout.dart';

class NamiLoadingIndicator
    extends StatelessWidget {
  final String? message;

  const NamiLoadingIndicator({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(
          32,
        ),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),

            if (message != null) ...[
              const SizedBox(
                height: 16,
              ),

              Text(
                message!,
                textAlign:
                    TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ProductCardSkeleton
    extends StatelessWidget {
  const ProductCardSkeleton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;

    final baseColor = darkMode
        ? AppColors.gray800
        : AppColors.gray200;

    return Container(
      decoration: BoxDecoration(
        color: darkMode
            ? AppColors.darkSurface
            : AppColors.white,
        borderRadius:
            BorderRadius.circular(
          14,
        ),
        border: Border.all(
          color: darkMode
              ? AppColors.darkDivider
              : AppColors.gray200,
        ),
      ),
      clipBehavior:
          Clip.antiAlias,
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              color: baseColor,
            ),
          ),

          Padding(
            padding:
                const EdgeInsets.all(
              14,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                _SkeletonLine(
                  width: 70,
                  color: baseColor,
                ),

                const SizedBox(
                  height: 10,
                ),

                _SkeletonLine(
                  width:
                      double.infinity,
                  height: 15,
                  color: baseColor,
                ),

                const SizedBox(
                  height: 7,
                ),

                _SkeletonLine(
                  width: 130,
                  height: 15,
                  color: baseColor,
                ),

                const SizedBox(
                  height: 14,
                ),

                _SkeletonLine(
                  width: 90,
                  height: 18,
                  color: baseColor,
                ),

                const SizedBox(
                  height: 14,
                ),

                _SkeletonLine(
                  width:
                      double.infinity,
                  height: 38,
                  color: baseColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProductGridSkeleton
    extends StatelessWidget {
  final int itemCount;

  const ProductGridSkeleton({
    super.key,
    this.itemCount = 8,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveGrid(
      itemCount: itemCount,
      itemBuilder: (
        context,
        index,
      ) {
        return const ProductCardSkeleton();
      },
    );
  }
}

class _SkeletonLine
    extends StatelessWidget {
  final double width;

  final double height;

  final Color color;

  const _SkeletonLine({
    required this.width,
    required this.color,
    this.height = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius:
            BorderRadius.circular(
          5,
        ),
      ),
    );
  }
}