import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  // Type Scale (minor third ratio: 1.25)
  static const double fontSize12 = 12.0;
  static const double fontSize14 = 14.0;
  static const double fontSize16 = 16.0;
  static const double fontSize18 = 18.0;
  static const double fontSize24 = 24.0;
  static const double fontSize32 = 32.0;
  static const double fontSize48 = 48.0;
  static const double fontSize72 = 72.0;

  // Display Styles
  static const TextStyle displayLarge = TextStyle(
    fontSize: fontSize48,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.02,
  );

  static const TextStyle displayMedium = TextStyle(
    fontSize: fontSize32,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.01,
  );

  static const TextStyle displaySmall = TextStyle(
    fontSize: fontSize24,
    fontWeight: FontWeight.w500,
  );

  // Heading Styles
  static const TextStyle headingLarge = TextStyle(
    fontSize: fontSize24,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle headingMedium = TextStyle(
    fontSize: fontSize18,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle headingSmall = TextStyle(
    fontSize: fontSize16,
    fontWeight: FontWeight.w500,
  );

  // Body Styles
  static const TextStyle bodyLarge = TextStyle(
    fontSize: fontSize18,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: fontSize16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: fontSize14,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  // UI Styles
  static const TextStyle uiLarge = TextStyle(
    fontSize: fontSize16,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle uiMedium = TextStyle(
    fontSize: fontSize14,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle uiSmall = TextStyle(
    fontSize: fontSize12,
    fontWeight: FontWeight.w500,
  );

  // Caption
  static const TextStyle caption = TextStyle(
    fontSize: fontSize12,
    fontWeight: FontWeight.w400,
    color: AppColors.n500,
  );

  // Verse Number
  static TextStyle verseNumber({required bool isDark}) => TextStyle(
    fontSize: fontSize12,
    fontWeight: FontWeight.w500,
    color: isDark ? AppColors.n400 : AppColors.n500,
  );

  // Bible Text (customizable size)
  static TextStyle bibleText({
    required double fontSize,
    required bool isDark,
    FontWeight fontWeight = FontWeight.w400,
  }) =>
      TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: 1.6,
        color: isDark ? AppColors.n50 : AppColors.n900,
      );
}