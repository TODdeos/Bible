class VerseParser {
  /// Parse a verse reference string like "1 1:1" or "Бытие 1:1"
  static VerseReference? parse(String reference) {
    final parts = reference.split(RegExp(r'[\s:]+'));

    if (parts.length < 3) return null;

    try {
      final bookId = int.tryParse(parts[0]);
      final chapter = int.tryParse(parts[1]);
      final verse = int.tryParse(parts[2]);

      if (bookId == null || chapter == null || verse == null) return null;

      return VerseReference(
        bookId: bookId,
        chapter: chapter,
        verse: verse,
      );
    } catch (_) {
      return null;
    }
  }

  /// Parse a range like "1 1:1-5" or "1 1:1 - 1:5"
  static VerseRange? parseRange(String range) {
    // Try single verse first
    final single = parse(range);
    if (single != null) {
      return VerseRange(
        bookId: single.bookId,
        chapter: single.chapter,
        startVerse: single.verse,
        endVerse: single.verse,
      );
    }

    // Try range format
    final parts = range.split(RegExp(r'[\s-]+'));
    if (parts.length < 4) return null;

    try {
      final bookId = int.tryParse(parts[0]);
      final chapter = int.tryParse(parts[1]);
      final startVerse = int.tryParse(parts[2]);
      final endVerse = int.tryParse(parts[3]);

      if (bookId == null || chapter == null || startVerse == null || endVerse == null) {
        return null;
      }

      return VerseRange(
        bookId: bookId,
        chapter: chapter,
        startVerse: startVerse,
        endVerse: endVerse,
      );
    } catch (_) {
      return null;
    }
  }

  /// Format a verse reference for display
  static String formatReference(int bookId, int chapter, int verse) {
    return '$bookId $chapter:$verse';
  }

  /// Format a verse range for display
  static String formatRange(int bookId, int chapter, int startVerse, int endVerse) {
    if (startVerse == endVerse) {
      return '$bookId $chapter:$startVerse';
    }
    return '$bookId $chapter:$startVerse-$endVerse';
  }
}

class VerseReference {
  final int bookId;
  final int chapter;
  final int verse;

  const VerseReference({
    required this.bookId,
    required this.chapter,
    required this.verse,
  });

  @override
  String toString() => '$bookId $chapter:$verse';
}

class VerseRange {
  final int bookId;
  final int chapter;
  final int startVerse;
  final int endVerse;

  const VerseRange({
    required this.bookId,
    required this.chapter,
    required this.startVerse,
    required this.endVerse,
  });

  bool get isSingleVerse => startVerse == endVerse;

  @override
  String toString() {
    if (isSingleVerse) {
      return '$bookId $chapter:$startVerse';
    }
    return '$bookId $chapter:$startVerse-$endVerse';
  }
}