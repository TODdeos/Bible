/// Helpers for multi-verse selection references and clipboard text.
class VerseSelection {
  VerseSelection._();

  /// e.g. `1:3`, `1:1–5`, `1:1, 3–4, 8`
  static String formatReference(int chapter, Iterable<int> verses) {
    final sorted = _sortedUnique(verses);
    if (sorted.isEmpty) return '$chapter';
    return '$chapter:${formatVerseSpan(sorted)}';
  }

  /// e.g. `3`, `1–5`, `1, 3–4, 8`
  static String formatVerseSpan(Iterable<int> verses) {
    final sorted = _sortedUnique(verses);
    if (sorted.isEmpty) return '';
    if (sorted.length == 1) return '${sorted.first}';

    final parts = <String>[];
    var start = sorted.first;
    var prev = sorted.first;

    for (var i = 1; i < sorted.length; i++) {
      final v = sorted[i];
      if (v == prev + 1) {
        prev = v;
        continue;
      }
      parts.add(start == prev ? '$start' : '$start–$prev');
      start = prev = v;
    }
    parts.add(start == prev ? '$start' : '$start–$prev');
    return parts.join(', ');
  }

  /// Clipboard body with optional book title line.
  static String formatCopyText({
    required String? bookName,
    required int chapter,
    required List<({int number, String text})> verses,
  }) {
    if (verses.isEmpty) return '';

    final numbers = verses.map((v) => v.number);
    final buffer = StringBuffer();
    if (bookName != null && bookName.isNotEmpty) {
      buffer.writeln('$bookName ${formatReference(chapter, numbers)}');
      buffer.writeln();
    }

    for (final verse in verses) {
      buffer.writeln('${verse.number} ${verse.text.trim()}');
    }
    return buffer.toString().trimRight();
  }

  static List<int> rangeInclusive(int a, int b) {
    final start = a < b ? a : b;
    final end = a < b ? b : a;
    return [for (var i = start; i <= end; i++) i];
  }

  static List<int> _sortedUnique(Iterable<int> verses) {
    final set = verses.toSet().toList()..sort();
    return set;
  }
}
