import 'package:flutter/material.dart';

class AppColors {
  // Light Theme Colors
  static const light = _LightColors();
  // Dark Theme Colors
  static const dark = _DarkColors();

  // Neutral Scale
  static const n50 = Color(0xFFFAFAFA);
  static const n100 = Color(0xFFF5F5F5);
  static const n200 = Color(0xFFE5E5E5);
  static const n300 = Color(0xFFD4D4D4);
  static const n400 = Color(0xFFA3A3A3);
  static const n500 = Color(0xFF737373);
  static const n600 = Color(0xFF525252);
  static const n700 = Color(0xFF404040);
  static const n800 = Color(0xFF262626);
  static const n900 = Color(0xFF171717);

  // Accent Colors
  static const accentPrimary = Color(0xFF2563EB);
  static const accentSecondary = Color(0xFF7C3AED);

  // Semantic Colors
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFEAB308);
  static const error = Color(0xFFEF4444);
  static const info = Color(0xFF3B82F6);
}

class _LightColors {
  const _LightColors();

  final background = AppColors.n50;
  final surface = Colors.white;
  final textPrimary = AppColors.n900;
  final textSecondary = AppColors.n600;
  final border = AppColors.n200;
  final divider = AppColors.n200;
  final icon = AppColors.n600;
  final iconSecondary = AppColors.n400;
}

class _DarkColors {
  const _DarkColors();

  final background = AppColors.n900;
  final surface = AppColors.n800;
  final textPrimary = AppColors.n50;
  final textSecondary = AppColors.n400;
  final border = AppColors.n700;
  final divider = AppColors.n700;
  final icon = AppColors.n400;
  final iconSecondary = AppColors.n500;
}
