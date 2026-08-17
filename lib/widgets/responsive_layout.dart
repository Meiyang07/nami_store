import 'package:flutter/material.dart';

import '../config/app_constants.dart';
import '../utils/responsive.dart';

class ResponsiveContent
    extends StatelessWidget {
  final Widget child;

  final double maxWidth;

  final EdgeInsetsGeometry? padding;

  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth =
        AppConstants.maxContentWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
        ),
        child: Padding(
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal:
                    Responsive.horizontalPadding(
                  context,
                ),
              ),
          child: child,
        ),
      ),
    );
  }
}

class ResponsiveGrid
    extends StatelessWidget {
  final int itemCount;

  final IndexedWidgetBuilder
      itemBuilder;

  final double mobileAspectRatio;

  final double tabletAspectRatio;

  final double desktopAspectRatio;

  final EdgeInsetsGeometry padding;

  final bool shrinkWrap;

  final ScrollPhysics? physics;

  const ResponsiveGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.mobileAspectRatio = 0.58,
    this.tabletAspectRatio = 0.62,
    this.desktopAspectRatio = 0.64,
    this.padding = EdgeInsets.zero,
    this.shrinkWrap = true,
    this.physics =
        const NeverScrollableScrollPhysics(),
  });

  @override
  Widget build(BuildContext context) {
    final columns =
        Responsive.productGridCount(
      context,
    );

    final spacing =
        Responsive.productGridSpacing(
      context,
    );

    final aspectRatio =
        Responsive.value<double>(
      context: context,
      mobile: mobileAspectRatio,
      tablet: tabletAspectRatio,
      desktop: desktopAspectRatio,
    );

    return GridView.builder(
      padding: padding,
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemCount: itemCount,
      gridDelegate:
          SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: aspectRatio,
      ),
      itemBuilder: itemBuilder,
    );
  }
}