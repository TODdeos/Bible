import '../constants/bible_books.dart';
import 'text_search.dart';

/// Parsed scripture location, e.g. Быт 4:3 → book 1, ch 4, v 3.
class ParsedReference {
  final int bookId;
  final String bookName;
  final String bookAbbreviate;
  final int chapter;
  final int verse;
  final int? endVerse;

  const ParsedReference({
    required this.bookId,
    required this.bookName,
    required this.bookAbbreviate,
    required this.chapter,
    required this.verse,
    this.endVerse,
  });

  bool get isRange => endVerse != null && endVerse != verse;

  @override
  String toString() {
    final span = isRange ? '$verse–$endVerse' : '$verse';
    return '$bookAbbreviate $chapter:$span';
  }
}

/// Resolves human scripture references like «Быт 4:3», «Псалом 140:1».
class ReferenceParser {
  ReferenceParser._();

  static final Map<String, _BookInfo> _aliasIndex = _buildAliasIndex();

  /// Sorted longest-first so «1 коринфянам» wins over shorter keys.
  static final List<MapEntry<String, _BookInfo>> _aliasesByLength =
      (_aliasIndex.entries.toList()
        ..sort((a, b) => b.key.length.compareTo(a.key.length)));

  static final RegExp _verseRef = RegExp(
    r'^(.+?)[\s.]*?(\d+)\s*[:\.,]\s*(\d+)(?:\s*[-–—]\s*(\d+))?$',
    unicode: true,
  );

  static final RegExp _chapterOnly = RegExp(
    r'^(.+?)[\s.]+(\d+)$',
    unicode: true,
  );

  static ParsedReference? parse(String input) {
    final raw = input.trim();
    if (raw.isEmpty) return null;

    final verseMatch = _verseRef.firstMatch(raw);
    if (verseMatch != null) {
      final book = _resolveBook(verseMatch.group(1)!);
      if (book == null) return null;
      final chapter = int.parse(verseMatch.group(2)!);
      final verse = int.parse(verseMatch.group(3)!);
      final end = verseMatch.group(4) != null
          ? int.parse(verseMatch.group(4)!)
          : null;
      if (!_isValidLocation(book, chapter, verse)) return null;
      if (end != null &&
          (end < verse || !_isValidLocation(book, chapter, end))) {
        return null;
      }
      return ParsedReference(
        bookId: book.id,
        bookName: book.name,
        bookAbbreviate: book.abbreviate,
        chapter: chapter,
        verse: verse,
        endVerse: end,
      );
    }

    final chapterMatch = _chapterOnly.firstMatch(raw);
    if (chapterMatch != null) {
      final book = _resolveBook(chapterMatch.group(1)!);
      if (book == null) return null;
      final chapter = int.parse(chapterMatch.group(2)!);
      if (chapter < 1 || chapter > book.chaptersCount) return null;
      return ParsedReference(
        bookId: book.id,
        bookName: book.name,
        bookAbbreviate: book.abbreviate,
        chapter: chapter,
        verse: 1,
      );
    }

    return null;
  }

  /// True when [input] looks like a location (book + numbers), even if unresolved.
  static bool looksLikeReference(String input) {
    final raw = input.trim();
    if (raw.isEmpty) return false;
    return _verseRef.hasMatch(raw) || _chapterOnly.hasMatch(raw);
  }

  static _BookInfo? _resolveBook(String rawBook) {
    final key = _normalize(rawBook);
    if (key.isEmpty) return null;

    final exact = _aliasIndex[key];
    if (exact != null) return exact;

    // Prefix / contains among aliases (unique match only).
    _BookInfo? found;
    for (final entry in _aliasesByLength) {
      if (entry.key.startsWith(key) || key.startsWith(entry.key)) {
        if (found != null && found.id != entry.value.id) return null;
        found = entry.value;
      }
    }
    return found;
  }

  static bool _isValidLocation(_BookInfo book, int chapter, int verse) {
    return chapter >= 1 &&
        chapter <= book.chaptersCount &&
        verse >= 1;
  }

  static String _normalize(String input) {
    var s = TextSearch.normalize(input);
    s = s.replaceAll(RegExp(r'[.\u00A0\s]+'), '');
    return s;
  }

  static Map<String, _BookInfo> _buildAliasIndex() {
    final map = <String, _BookInfo>{};

    void add(_BookInfo book, String alias) {
      final key = _normalize(alias);
      if (key.isEmpty) return;
      map.putIfAbsent(key, () => book);
    }

    for (final raw in BibleBooks.allBooks) {
      final book = _BookInfo(
        id: raw['id'] as int,
        name: raw['name'] as String,
        abbreviate: raw['abbreviate'] as String,
        chaptersCount: raw['chapters_count'] as int,
      );
      add(book, book.name);
      add(book, book.abbreviate);
    }

    // Common alternate names / spellings (Russian usage).
    const extras = <int, List<String>>{
      1: ['Быт', 'Бытия'],
      2: ['Исх', 'Исхода'],
      6: ['ИсНав', 'ИисНав', 'Иисуса Навина', 'Навина', 'И.Нав'],
      7: ['Суд', 'Судей Израилевых', 'Книга Судей'],
      9: ['1Царств', '1-я Царств', '1-е Царств', 'I Царств'],
      10: ['2Царств', '2-я Царств', '2-е Царств', 'II Царств'],
      11: ['3Царств', '3-я Царств', '3-е Царств', 'III Царств'],
      12: ['4Царств', '4-я Царств', '4-е Царств', 'IV Царств'],
      13: ['1Пар', '1Паралипоменон', '1 Хроник', '1Хр'],
      14: ['2Пар', '2Паралипоменон', '2 Хроник', '2Хр'],
      19: [
        'Псалом',
        'Псалмы',
        'Псалм',
        'Псалтирь',
        'Пс',
        'Psalm',
        'Psalms',
      ],
      20: ['Притч', 'Притчи Соломона'],
      21: ['Еккл', 'Экклезиаст', 'Екклезиаст'],
      22: ['Песн', 'Песни Песней', 'ПП'],
      23: ['Исаии', 'Ис'],
      40: ['Матфея', 'от Матфея', 'Матф'],
      41: ['Марка', 'от Марка'],
      42: ['Луки', 'от Луки'],
      43: ['Иоанна', 'от Иоанна', 'Иоан'],
      44: ['Деян', 'Деяния Апостолов', 'Деяния апостолов'],
      45: ['Римл', 'к Римлянам'],
      46: ['1Кор', '1 Коринфянам', 'к Коринфянам'],
      66: ['Откр', 'Апокалипсис', 'Откровение Иоанна'],
    };

    for (final entry in extras.entries) {
      final raw = BibleBooks.allBooks.firstWhere((b) => b['id'] == entry.key);
      final book = _BookInfo(
        id: raw['id'] as int,
        name: raw['name'] as String,
        abbreviate: raw['abbreviate'] as String,
        chaptersCount: raw['chapters_count'] as int,
      );
      for (final alias in entry.value) {
        add(book, alias);
      }
    }

    return map;
  }
}

class _BookInfo {
  final int id;
  final String name;
  final String abbreviate;
  final int chaptersCount;

  const _BookInfo({
    required this.id,
    required this.name,
    required this.abbreviate,
    required this.chaptersCount,
  });
}
