import 'package:flutter/foundation.dart';

class ReadingState {
  final int currentBookId;
  final int currentChapter;
  final int currentVerse;
  final Set<int> selectedVerses;

  /// Fixed end of a shift-range selection; [currentVerse] is the moving end.
  final int selectionAnchor;
  final List<int> selectedTranslationIds;
  final bool isParallelMode;
  final double fontSize;
  final bool isDarkMode;

  /// Bumps when the UI should scroll the target verse into view.
  final int focusRequestId;

  const ReadingState({
    this.currentBookId = 1, // Бытие (Genesis)
    this.currentChapter = 1,
    this.currentVerse = 1,
    this.selectedVerses = const {1},
    this.selectionAnchor = 1,
    this.selectedTranslationIds = const [1], // Синодальный перевод
    this.isParallelMode = false,
    this.fontSize = 16.0,
    this.isDarkMode = false,
    this.focusRequestId = 0,
  });

  bool isVerseSelected(int verse) => selectedVerses.contains(verse);

  ReadingState copyWith({
    int? currentBookId,
    int? currentChapter,
    int? currentVerse,
    Set<int>? selectedVerses,
    int? selectionAnchor,
    List<int>? selectedTranslationIds,
    bool? isParallelMode,
    double? fontSize,
    bool? isDarkMode,
    int? focusRequestId,
  }) {
    return ReadingState(
      currentBookId: currentBookId ?? this.currentBookId,
      currentChapter: currentChapter ?? this.currentChapter,
      currentVerse: currentVerse ?? this.currentVerse,
      selectedVerses: selectedVerses ?? this.selectedVerses,
      selectionAnchor: selectionAnchor ?? this.selectionAnchor,
      selectedTranslationIds:
          selectedTranslationIds ?? this.selectedTranslationIds,
      isParallelMode: isParallelMode ?? this.isParallelMode,
      fontSize: fontSize ?? this.fontSize,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      focusRequestId: focusRequestId ?? this.focusRequestId,
    );
  }

  String get location => '$currentBookId $currentChapter:$currentVerse';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReadingState &&
        other.currentBookId == currentBookId &&
        other.currentChapter == currentChapter &&
        other.currentVerse == currentVerse &&
        setEquals(other.selectedVerses, selectedVerses) &&
        other.selectionAnchor == selectionAnchor &&
        listEquals(other.selectedTranslationIds, selectedTranslationIds) &&
        other.isParallelMode == isParallelMode &&
        other.fontSize == fontSize &&
        other.isDarkMode == isDarkMode &&
        other.focusRequestId == focusRequestId;
  }

  @override
  int get hashCode => Object.hash(
        currentBookId,
        currentChapter,
        currentVerse,
        Object.hashAll(selectedVerses),
        selectionAnchor,
        Object.hashAll(selectedTranslationIds),
        isParallelMode,
        fontSize,
        isDarkMode,
        focusRequestId,
      );
}
