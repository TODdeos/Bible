import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/bible_books.dart';
import '../../core/utils/verse_selection.dart';
import '../../data/models/book.dart';
import '../../data/models/verse.dart';
import '../../data/repositories/bible_repository.dart';
import '../../domain/entities/reading_state.dart';

final bibleRepositoryProvider = Provider<BibleRepository>((ref) {
  return BibleRepository();
});

final readingStateProvider =
    StateNotifierProvider<ReadingStateNotifier, ReadingState>((ref) {
  return ReadingStateNotifier(ref);
});

class ReadingHistoryEntry {
  final int bookId;
  final int chapter;
  final int verse;
  final int translationId;
  final DateTime readAt;

  const ReadingHistoryEntry({
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.translationId,
    required this.readAt,
  });

  factory ReadingHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ReadingHistoryEntry(
      bookId: json['book_id'] as int,
      chapter: json['chapter'] as int,
      verse: json['verse'] as int,
      translationId: json['translation_id'] as int,
      readAt: DateTime.parse(json['read_at'] as String),
    );
  }
}

class ReadingStateNotifier extends StateNotifier<ReadingState> {
  final Ref _ref;
  final BibleRepository _repository;
  bool _restored = false;

  ReadingStateNotifier(this._ref)
      : _repository = _ref.read(bibleRepositoryProvider),
        super(const ReadingState()) {
    _restoreLastPosition();
  }

  static const _bookKey = 'reading_book_id';
  static const _chapterKey = 'reading_chapter';
  static const _verseKey = 'reading_verse';
  static const _translationsKey = 'reading_translation_ids';
  static const _parallelKey = 'reading_parallel_mode';

  Future<void> _restoreLastPosition() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bookId = prefs.getInt(_bookKey);
      if (bookId == null) {
        _restored = true;
        return;
      }

      final chapter = prefs.getInt(_chapterKey) ?? 1;
      final verse = prefs.getInt(_verseKey) ?? 1;
      final parallel = prefs.getBool(_parallelKey) ?? false;
      final idsRaw = prefs.getString(_translationsKey);
      final translationIds = idsRaw == null || idsRaw.isEmpty
          ? const [1]
          : idsRaw
              .split(',')
              .map(int.tryParse)
              .whereType<int>()
              .toList();

      state = state.copyWith(
        currentBookId: bookId,
        currentChapter: chapter,
        currentVerse: verse,
        selectedVerses: {verse},
        selectionAnchor: verse,
        selectedTranslationIds:
            translationIds.isEmpty ? const [1] : translationIds,
        isParallelMode: parallel,
        focusRequestId: state.focusRequestId + 1,
      );
    } finally {
      _restored = true;
    }
  }

  Future<void> _persistPosition() async {
    if (!_restored) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_bookKey, state.currentBookId);
    await prefs.setInt(_chapterKey, state.currentChapter);
    await prefs.setInt(_verseKey, state.currentVerse);
    await prefs.setString(
      _translationsKey,
      state.selectedTranslationIds.join(','),
    );
    await prefs.setBool(_parallelKey, state.isParallelMode);
  }

  Future<void> navigateToBook(int bookId) async {
    state = state.copyWith(
      currentBookId: bookId,
      currentChapter: 1,
      currentVerse: 1,
      selectedVerses: const {1},
      selectionAnchor: 1,
      focusRequestId: state.focusRequestId + 1,
    );
    await _persistPosition();
    await _addToHistory();
  }

  Future<void> navigateToChapter(int chapter) async {
    state = state.copyWith(
      currentChapter: chapter,
      currentVerse: 1,
      selectedVerses: const {1},
      selectionAnchor: 1,
      focusRequestId: state.focusRequestId + 1,
    );
    await _persistPosition();
    await _addToHistory();
  }

  bool get canNavigatePreviousChapter {
    if (state.currentChapter > 1) return true;
    return BibleBooks.indexOfBook(state.currentBookId) > 0;
  }

  Future<int> _chaptersCountFor(int bookId) {
    return _repository.getChaptersCount(
      bookId: bookId,
      translationId: state.selectedTranslationIds.first,
    );
  }

  /// Previous chapter, or last chapter of the previous book.
  Future<void> navigatePreviousChapter() async {
    if (state.currentChapter > 1) {
      await navigateToChapter(state.currentChapter - 1);
      return;
    }
    final idx = BibleBooks.indexOfBook(state.currentBookId);
    if (idx <= 0) return;
    final prev = BibleBooks.allBooks[idx - 1];
    final prevBookId = prev['id'] as int;
    final lastChapter = await _chaptersCountFor(prevBookId);
    await navigateToLocation(
      bookId: prevBookId,
      chapter: lastChapter,
      verse: 1,
    );
  }

  /// Next chapter, or first chapter of the next book.
  Future<void> navigateNextChapter() async {
    final maxChapter = await _chaptersCountFor(state.currentBookId);
    if (state.currentChapter < maxChapter) {
      await navigateToChapter(state.currentChapter + 1);
      return;
    }
    final idx = BibleBooks.indexOfBook(state.currentBookId);
    if (idx < 0 || idx >= BibleBooks.allBooks.length - 1) return;
    final next = BibleBooks.allBooks[idx + 1];
    await navigateToLocation(
      bookId: next['id'] as int,
      chapter: 1,
      verse: 1,
    );
  }

  /// Move selection within the current chapter (clamped to [1, maxVerse]).
  Future<void> navigateAdjacentVerse({
    required int delta,
    required int maxVerse,
  }) async {
    if (maxVerse < 1) return;
    final next = (state.currentVerse + delta).clamp(1, maxVerse);
    if (next == state.currentVerse && state.selectedVerses.length == 1) {
      return;
    }
    state = state.copyWith(
      currentVerse: next,
      selectedVerses: {next},
      selectionAnchor: next,
      focusRequestId: state.focusRequestId + 1,
    );
    await _persistPosition();
  }

  /// Extend range selection with Shift+↑/↓ from [selectionAnchor].
  Future<void> extendAdjacentVerseSelection({
    required int delta,
    required int maxVerse,
  }) async {
    if (maxVerse < 1) return;
    final next = (state.currentVerse + delta).clamp(1, maxVerse);
    if (next == state.currentVerse) return;
    final range =
        VerseSelection.rangeInclusive(state.selectionAnchor, next);
    state = state.copyWith(
      currentVerse: next,
      selectedVerses: range.toSet(),
      focusRequestId: state.focusRequestId + 1,
    );
    await _persistPosition();
  }

  Future<void> navigateToVerse(int verse) async {
    selectVerse(verse);
    await _persistPosition();
  }

  /// Replace selection with a single verse (plain click).
  void selectVerse(int verse) {
    state = state.copyWith(
      currentVerse: verse,
      selectedVerses: {verse},
      selectionAnchor: verse,
    );
  }

  /// Ctrl/Cmd-click: add or remove a verse without clearing others.
  void toggleVerseSelection(int verse) {
    final next = Set<int>.from(state.selectedVerses);
    if (next.contains(verse)) {
      if (next.length == 1) return; // keep at least one
      next.remove(verse);
      final sorted = next.toList()..sort();
      final focus = next.contains(state.currentVerse)
          ? state.currentVerse
          : sorted.last;
      state = state.copyWith(
        selectedVerses: next,
        currentVerse: focus,
        selectionAnchor: focus,
      );
    } else {
      next.add(verse);
      state = state.copyWith(
        selectedVerses: next,
        currentVerse: verse,
        selectionAnchor: verse,
      );
    }
  }

  /// Shift-click / Shift+arrows: select inclusive range from anchor to [verse].
  void selectVerseRange(int verse) {
    final range =
        VerseSelection.rangeInclusive(state.selectionAnchor, verse);
    state = state.copyWith(
      currentVerse: verse,
      selectedVerses: range.toSet(),
    );
  }

  void clearVerseSelection() {
    state = state.copyWith(
      selectedVerses: {state.currentVerse},
      selectionAnchor: state.currentVerse,
    );
  }

  /// Jump to book + chapter + verse and scroll it into view (search, bookmarks).
  Future<void> navigateToLocation({
    required int bookId,
    required int chapter,
    required int verse,
  }) async {
    state = state.copyWith(
      currentBookId: bookId,
      currentChapter: chapter,
      currentVerse: verse,
      selectedVerses: {verse},
      selectionAnchor: verse,
      focusRequestId: state.focusRequestId + 1,
    );
    await _persistPosition();
    await _addToHistory();
  }

  void setFontSize(double size) {
    state = state.copyWith(fontSize: size);
  }

  void toggleParallelMode() {
    state = state.copyWith(isParallelMode: !state.isParallelMode);
    _persistPosition();
  }

  void setTranslations(List<int> translationIds) {
    state = state.copyWith(selectedTranslationIds: translationIds);
    _persistPosition();
  }

  /// Set the primary (leftmost) translation used for single-pane reading.
  Future<void> setPrimaryTranslation(int translationId) async {
    if (state.isParallelMode) {
      final rest = state.selectedTranslationIds
          .where((id) => id != translationId)
          .toList();
      state = state.copyWith(
        selectedTranslationIds: [translationId, ...rest],
      );
    } else {
      state = state.copyWith(selectedTranslationIds: [translationId]);
    }
    final maxChapter = await _chaptersCountFor(state.currentBookId);
    if (state.currentChapter > maxChapter) {
      state = state.copyWith(
        currentChapter: maxChapter,
        currentVerse: 1,
        selectedVerses: const {1},
        selectionAnchor: 1,
        focusRequestId: state.focusRequestId + 1,
      );
    }
    await _persistPosition();
  }

  void addTranslation(int translationId) {
    if (!state.selectedTranslationIds.contains(translationId)) {
      state = state.copyWith(
        selectedTranslationIds: [
          ...state.selectedTranslationIds,
          translationId,
        ],
      );
      _persistPosition();
    }
  }

  void removeTranslation(int translationId) {
    if (state.selectedTranslationIds.length > 1) {
      state = state.copyWith(
        selectedTranslationIds: state.selectedTranslationIds
            .where((id) => id != translationId)
            .toList(),
      );
      _persistPosition();
    }
  }

  Future<void> _addToHistory() async {
    await _repository.addToHistory(
      bookId: state.currentBookId,
      chapter: state.currentChapter,
      verse: state.currentVerse,
      translationId: state.selectedTranslationIds.first,
    );
    _ref.invalidate(readingHistoryProvider);
  }
}

/// Only reload when book / chapter / translation change — not on verse select.
final currentChapterProvider = FutureProvider<Chapter>((ref) async {
  final bookId =
      ref.watch(readingStateProvider.select((s) => s.currentBookId));
  final chapterNumber =
      ref.watch(readingStateProvider.select((s) => s.currentChapter));
  final translationId = ref.watch(
    readingStateProvider.select((s) => s.selectedTranslationIds.first),
  );
  final repository = ref.read(bibleRepositoryProvider);
  return repository.getChapter(
    bookId: bookId,
    chapterNumber: chapterNumber,
    translationId: translationId,
  );
});

final parallelVersesProvider = FutureProvider<List<Verse>>((ref) async {
  final isParallelMode =
      ref.watch(readingStateProvider.select((s) => s.isParallelMode));
  final bookId =
      ref.watch(readingStateProvider.select((s) => s.currentBookId));
  final chapter =
      ref.watch(readingStateProvider.select((s) => s.currentChapter));
  final translationIds = ref.watch(
    readingStateProvider.select((s) => s.selectedTranslationIds),
  );
  final repository = ref.read(bibleRepositoryProvider);

  if (!isParallelMode || translationIds.length < 2) {
    return [];
  }

  return repository.getParallelVerses(
    bookId: bookId,
    chapter: chapter,
    translationIds: translationIds,
  );
});

final booksProvider = FutureProvider<List<Book>>((ref) async {
  final repository = ref.read(bibleRepositoryProvider);
  return repository.getBooks();
});

final currentBookProvider = FutureProvider<Book?>((ref) async {
  final bookId =
      ref.watch(readingStateProvider.select((s) => s.currentBookId));
  final translationId = ref.watch(
    readingStateProvider.select((s) => s.selectedTranslationIds.first),
  );
  final repository = ref.read(bibleRepositoryProvider);
  final book = await repository.getBookById(bookId);
  if (book == null) return null;
  final chaptersCount = await repository.getChaptersCount(
    bookId: bookId,
    translationId: translationId,
  );
  return book.copyWith(chaptersCount: chaptersCount);
});

/// Chapter count for any book in the currently selected primary translation.
final chaptersCountProvider =
    FutureProvider.family<int, int>((ref, bookId) async {
  final translationId = ref.watch(
    readingStateProvider.select((s) => s.selectedTranslationIds.first),
  );
  final repository = ref.read(bibleRepositoryProvider);
  return repository.getChaptersCount(
    bookId: bookId,
    translationId: translationId,
  );
});

final translationsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.read(bibleRepositoryProvider);
  return repository.getTranslations();
});

/// Recent places, deduped by book+chapter (latest verse kept).
final readingHistoryProvider =
    FutureProvider<List<ReadingHistoryEntry>>((ref) async {
  final repository = ref.read(bibleRepositoryProvider);
  final rows = await repository.getReadingHistory(limit: 40);
  final seen = <String>{};
  final result = <ReadingHistoryEntry>[];
  for (final row in rows) {
    final entry = ReadingHistoryEntry.fromJson(row);
    final key = '${entry.bookId}:${entry.chapter}';
    if (seen.add(key)) {
      result.add(entry);
    }
    if (result.length >= 12) break;
  }
  return result;
});
