import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_spacing.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: AppColors.accentPrimary,
        secondary: AppColors.accentSecondary,
        surface: AppColors.light.surface,
        background: AppColors.light.background,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.light.textPrimary,
        onBackground: AppColors.light.textPrimary,
      ),
      scaffoldBackgroundColor: AppColors.light.background,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.light.surface,
        foregroundColor: AppColors.light.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.light.divider,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardTheme(
        color: AppColors.light.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          side: BorderSide(color: AppColors.light.border),
        ),
      ),
      iconTheme: IconThemeData(
        color: AppColors.light.icon,
        size: AppSpacing.iconSizeMedium,
      ),
      textTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge.copyWith(color: AppColors.light.textPrimary),
        displayMedium: AppTextStyles.displayMedium.copyWith(color: AppColors.light.textPrimary),
        displaySmall: AppTextStyles.displaySmall.copyWith(color: AppColors.light.textPrimary),
        headlineLarge: AppTextStyles.headingLarge.copyWith(color: AppColors.light.textPrimary),
        headlineMedium: AppTextStyles.headingMedium.copyWith(color: AppColors.light.textPrimary),
        headlineSmall: AppTextStyles.headingSmall.copyWith(color: AppColors.light.textPrimary),
        bodyLarge: AppTextStyles.bodyLarge.copyWith(color: AppColors.light.textPrimary),
        bodyMedium: AppTextStyles.bodyMedium.copyWith(color: AppColors.light.textPrimary),
        bodySmall: AppTextStyles.bodySmall.copyWith(color: AppColors.light.textSecondary),
        labelLarge: AppTextStyles.uiLarge.copyWith(color: AppColors.light.textPrimary),
        labelMedium: AppTextStyles.uiMedium.copyWith(color: AppColors.light.textPrimary),
        labelSmall: AppTextStyles.uiSmall.copyWith(color: AppColors.light.textSecondary),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: AppColors.info,
        secondary: AppColors.accentSecondary,
        surface: AppColors.dark.surface,
        background: AppColors.dark.background,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.dark.textPrimary,
        onBackground: AppColors.dark.textPrimary,
      ),
      scaffoldBackgroundColor: AppColors.dark.background,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.dark.surface,
        foregroundColor: AppColors.dark.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.dark.divider,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardTheme(
        color: AppColors.dark.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          side: BorderSide(color: AppColors.dark.border),
        ),
      ),
      iconTheme: IconThemeData(
        color: AppColors.dark.icon,
        size: AppSpacing.iconSizeMedium,
      ),
      textTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge.copyWith(color: AppColors.dark.textPrimary),
        displayMedium: AppTextStyles.displayMedium.copyWith(color: AppColors.dark.textPrimary),
        displaySmall: AppTextStyles.displaySmall.copyWith(color: AppColors.dark.textPrimary),
        headlineLarge: AppTextStyles.headingLarge.copyWith(color: AppColors.dark.textPrimary),
        headlineMedium: AppTextStyles.headingMedium.copyWith(color: AppColors.dark.textPrimary),
        headlineSmall: AppTextStyles.headingSmall.copyWith(color: AppColors.dark.textPrimary),
        bodyLarge: AppTextStyles.bodyLarge.copyWith(color: AppColors.dark.textPrimary),
        bodyMedium: AppTextStyles.bodyMedium.copyWith(color: AppColors.dark.textPrimary),
        bodySmall: AppTextStyles.bodySmall.copyWith(color: AppColors.dark.textSecondary),
        labelLarge: AppTextStyles.uiLarge.copyWith(color: AppColors.dark.textPrimary),
        labelMedium: AppTextStyles.uiMedium.copyWith(color: AppColors.dark.textPrimary),
        labelSmall: AppTextStyles.uiSmall.copyWith(color: AppColors.dark.textSecondary),
      ),
    );
  }
}