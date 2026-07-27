import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});

class SettingsState {
  final ThemeMode themeMode;
  final double fontSize;
  final bool showVerseNumbers;
  final bool showChapterHeaders;

  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.fontSize = 16.0,
    this.showVerseNumbers = true,
    this.showChapterHeaders = true,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    double? fontSize,
    bool? showVerseNumbers,
    bool? showChapterHeaders,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      fontSize: fontSize ?? this.fontSize,
      showVerseNumbers: showVerseNumbers ?? this.showVerseNumbers,
      showChapterHeaders: showChapterHeaders ?? this.showChapterHeaders,
    );
  }

  /// Explicit dark preference only — for chrome colors use
  /// `Theme.of(context).brightness` (handles [ThemeMode.system]).
  bool get prefersDark => themeMode == ThemeMode.dark;
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState()) {
    _loadSettings();
  }

  static const _themeModeKey = 'theme_mode';
  static const _fontSizeKey = 'font_size';
  static const _showVerseNumbersKey = 'show_verse_numbers';
  static const _showChapterHeadersKey = 'show_chapter_headers';

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final themeModeIndex = (prefs.getInt(_themeModeKey) ?? 0)
        .clamp(0, ThemeMode.values.length - 1);
    final fontSize = prefs.getDouble(_fontSizeKey) ?? 16.0;
    final showVerseNumbers = prefs.getBool(_showVerseNumbersKey) ?? true;
    final showChapterHeaders = prefs.getBool(_showChapterHeadersKey) ?? true;

    state = SettingsState(
      themeMode: ThemeMode.values[themeModeIndex],
      fontSize: fontSize,
      showVerseNumbers: showVerseNumbers,
      showChapterHeaders: showChapterHeaders,
    );
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeModeKey, state.themeMode.index);
    await prefs.setDouble(_fontSizeKey, state.fontSize);
    await prefs.setBool(_showVerseNumbersKey, state.showVerseNumbers);
    await prefs.setBool(_showChapterHeadersKey, state.showChapterHeaders);
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _saveSettings();
  }

  /// Toggle light ↔ dark based on currently resolved brightness.
  void toggleTheme({required bool currentlyDark}) {
    setThemeMode(currentlyDark ? ThemeMode.light : ThemeMode.dark);
  }

  void setFontSize(double size) {
    state = state.copyWith(fontSize: size);
    _saveSettings();
  }

  void toggleVerseNumbers() {
    state = state.copyWith(showVerseNumbers: !state.showVerseNumbers);
    _saveSettings();
  }

  void toggleChapterHeaders() {
    state = state.copyWith(showChapterHeaders: !state.showChapterHeaders);
    _saveSettings();
  }
}

// Sidebar state
final sidebarProvider = StateProvider<bool>((ref) => true);

// Search panel state
final searchPanelProvider = StateProvider<bool>((ref) => false);

// Bookmarks panel state
final bookmarksPanelProvider = StateProvider<bool>((ref) => false);