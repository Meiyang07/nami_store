import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle logo({
    Color color = AppColors.black,
  }) {
    return GoogleFonts.inter(
      fontSize: 28,
      fontWeight: FontWeight.w800,
      letterSpacing: 7,
      color: color,
    );
  }

  static TextStyle heroTitle({
    Color color = AppColors.black,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: 64,
      height: 1.05,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  static TextStyle displayLarge({
    Color color = AppColors.black,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: 52,
      height: 1.1,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  static TextStyle displayMedium({
    Color color = AppColors.black,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: 42,
      height: 1.15,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  static TextStyle headingLarge({
    Color color = AppColors.black,
  }) {
    return GoogleFonts.inter(
      fontSize: 32,
      height: 1.2,
      fontWeight: FontWeight.w700,
      color: color,
    );
  }

  static TextStyle headingMedium({
    Color color = AppColors.black,
  }) {
    return GoogleFonts.inter(
      fontSize: 24,
      height: 1.25,
      fontWeight: FontWeight.w700,
      color: color,
    );
  }

  static TextStyle headingSmall({
    Color color = AppColors.black,
  }) {
    return GoogleFonts.inter(
      fontSize: 20,
      height: 1.3,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  static TextStyle title({
    Color color = AppColors.black,
  }) {
    return GoogleFonts.inter(
      fontSize: 18,
      height: 1.4,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  static TextStyle bodyLarge({
    Color color = AppColors.black,
  }) {
    return GoogleFonts.inter(
      fontSize: 16,
      height: 1.6,
      fontWeight: FontWeight.w400,
      color: color,
    );
  }

  static TextStyle bodyMedium({
    Color color = AppColors.gray600,
  }) {
    return GoogleFonts.inter(
      fontSize: 14,
      height: 1.5,
      fontWeight: FontWeight.w400,
      color: color,
    );
  }

  static TextStyle bodySmall({
    Color color = AppColors.gray500,
  }) {
    return GoogleFonts.inter(
      fontSize: 12,
      height: 1.5,
      fontWeight: FontWeight.w400,
      color: color,
    );
  }

  static TextStyle button({
    Color color = AppColors.white,
  }) {
    return GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
      color: color,
    );
  }

  static TextStyle price({
    Color color = AppColors.black,
  }) {
    return GoogleFonts.inter(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: color,
    );
  }

  static TextStyle label({
    Color color = AppColors.gray600,
  }) {
    return GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.8,
      color: color,
    );
  }
}