import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Main brand colors
  static const Color black = Color(0xFF111111);
  static const Color pureBlack = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF8F7F4);

  // Neutral palette
  static const Color gray50 = Color(0xFFFAFAFA);
  static const Color gray100 = Color(0xFFF5F5F5);
  static const Color gray200 = Color(0xFFE7E7E7);
  static const Color gray300 = Color(0xFFD4D4D4);
  static const Color gray400 = Color(0xFFA3A3A3);
  static const Color gray500 = Color(0xFF737373);
  static const Color gray600 = Color(0xFF525252);
  static const Color gray700 = Color(0xFF404040);
  static const Color gray800 = Color(0xFF262626);
  static const Color gray900 = Color(0xFF171717);

  // Subtle premium accent
  static const Color taupe = Color(0xFF8A7867);
  static const Color lightTaupe = Color(0xFFEDE7E1);

  // Status colors
  static const Color success = Color(0xFF2E7D5A);
  static const Color warning = Color(0xFFC38328);
  static const Color error = Color(0xFFB3261E);
  static const Color info = Color(0xFF356A8A);

  // Light theme
  static const Color lightBackground = offWhite;
  static const Color lightSurface = white;
  static const Color lightTextPrimary = black;
  static const Color lightTextSecondary = gray600;
  static const Color lightDivider = gray200;

  // Dark theme
  static const Color darkBackground = Color(0xFF101010);
  static const Color darkSurface = Color(0xFF181818);
  static const Color darkSurfaceSecondary = Color(0xFF222222);
  static const Color darkTextPrimary = Color(0xFFF7F7F7);
  static const Color darkTextSecondary = Color(0xFFB5B5B5);
  static const Color darkDivider = Color(0xFF303030);
}