import 'package:flutter/material.dart';

extension ThemeBrightnessX on BuildContext {
  /// Resolved brightness from [ThemeMode] (including system).
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
