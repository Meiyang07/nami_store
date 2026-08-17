import 'package:flutter/material.dart';

import '../config/app_constants.dart';

enum DeviceType {
  mobile,
  tablet,
  desktop,
}

class Responsive {
  Responsive._();

  static bool isMobile(BuildContext context) {
    return MediaQuery.sizeOf(context).width <
        AppConstants.mobileBreakpoint;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return width >= AppConstants.mobileBreakpoint &&
        width <= AppConstants.desktopBreakpoint;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.sizeOf(context).width >
        AppConstants.desktopBreakpoint;
  }

  static DeviceType deviceType(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width < AppConstants.mobileBreakpoint) {
      return DeviceType.mobile;
    }

    if (width <= AppConstants.desktopBreakpoint) {
      return DeviceType.tablet;
    }

    return DeviceType.desktop;
  }

  static T value<T>({
    required BuildContext context,
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop(context)) {
      return desktop ?? tablet ?? mobile;
    }

    if (isTablet(context)) {
      return tablet ?? mobile;
    }

    return mobile;
  }

  static double horizontalPadding(BuildContext context) {
    return value<double>(
      context: context,
      mobile: AppConstants.mobileContentPadding,
      tablet: AppConstants.tabletContentPadding,
      desktop: AppConstants.desktopContentPadding,
    );
  }

  static int productGridCount(BuildContext context) {
    return value<int>(
      context: context,
      mobile: 2,
      tablet: 3,
      desktop: 4,
    );
  }

  static double productGridSpacing(
    BuildContext context,
  ) {
    return value<double>(
      context: context,
      mobile: 12,
      tablet: 18,
      desktop: 24,
    );
  }

  static double heroTitleSize(BuildContext context) {
    return value<double>(
      context: context,
      mobile: 42,
      tablet: 54,
      desktop: 72,
    );
  }

  static EdgeInsets pagePadding(
    BuildContext context,
  ) {
    final horizontal = horizontalPadding(context);

    return EdgeInsets.symmetric(
      horizontal: horizontal,
      vertical: isMobile(context) ? 24 : 32,
    );
  }
}