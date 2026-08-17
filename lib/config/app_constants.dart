class AppConstants {
  AppConstants._();

  // Application
  static const String appName = 'नाMI Store';
  static const String brandName = 'नाMI';
  static const String tagline = 'Wear Your Story.';

  // Currency
  static const String currencyCode = 'NPR';
  static const String currencySymbol = 'Rs.';

  // API product prices are treated as USD.
  static const double usdToNpr = 135;

  // Layout
  static const double maxContentWidth = 1440;
  static const double desktopContentPadding = 48;
  static const double tabletContentPadding = 28;
  static const double mobileContentPadding = 16;

  // Responsive breakpoints
  static const double mobileBreakpoint = 768;
  static const double desktopBreakpoint = 1200;

  // Cart / Delivery
  static const double freeDeliveryThreshold = 2000;
  static const double defaultDeliveryFee = 150;

  // API
  static const int apiTimeoutSeconds = 20;

  // Product clothing sizes
  static const List<String> clothingSizes = [
    'XS',
    'S',
    'M',
    'L',
    'XL',
    'XXL',
  ];

  // Product clothing colors
  static const List<String> clothingColors = [
    'Black',
    'White',
    'Gray',
    'Navy',
    'Brown',
  ];

  // Nepal provinces
  static const List<String> nepalProvinces = [
    'Koshi',
    'Madhesh',
    'Bagmati',
    'Gandaki',
    'Lumbini',
    'Karnali',
    'Sudurpashchim',
  ];

  static int usdToNprAmount(double usdAmount) {
    return (usdAmount * usdToNpr).round();
  }

  static String formatNpr(num amount) {
    final roundedAmount = amount.round();

    final value = roundedAmount.toString();

    if (value.length <= 3) {
      return '$currencySymbol $value';
    }

    final lastThree = value.substring(value.length - 3);
    var remaining = value.substring(0, value.length - 3);

    final parts = <String>[];

    while (remaining.length > 2) {
      parts.insert(
        0,
        remaining.substring(remaining.length - 2),
      );

      remaining = remaining.substring(
        0,
        remaining.length - 2,
      );
    }

    if (remaining.isNotEmpty) {
      parts.insert(0, remaining);
    }

    return '$currencySymbol ${parts.join(',')},$lastThree';
  }

  static String formatUsdAsNpr(double usdAmount) {
    return formatNpr(
      usdToNprAmount(usdAmount),
    );
  }
}