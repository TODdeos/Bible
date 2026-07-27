/// Case-insensitive, multi-word, typo-tolerant verse search (optimized).
class TextSearch {
  TextSearch._();

  static final RegExp _tokenSplit = RegExp(r'[^a-zа-я0-9]+');

  /// Normalize for comparison: lower case, ё→е.
  static String normalize(String input) {
    return input.toLowerCase().replaceAll('ё', 'е');
  }

  /// Split into searchable tokens.
  static List<String> tokenize(String input) {
    final normalized = normalize(input.trim());
    if (normalized.isEmpty) return const [];
    return normalized
        .split(_tokenSplit)
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
  }

  /// Max Levenshtein distance allowed for a token of given length.
  static int maxDistanceFor(int length) {
    if (length < 4) return 0;
    if (length <= 6) return 1;
    return 2;
  }

  /// Score using a prebuilt [SearchDocument] (avoids re-normalizing).
  static double? scoreDocument(
    SearchDocument doc,
    String query, {
    bool allowFuzzy = true,
  }) {
    final q = normalize(query.trim());
    if (q.isEmpty) return null;
    final queryTokens = tokenize(q);
    if (queryTokens.isEmpty) return null;
    return _scorePrepared(doc, q, queryTokens, allowFuzzy: allowFuzzy);
  }

  static double? _scorePrepared(
    SearchDocument doc,
    String normalizedQuery,
    List<String> queryTokens, {
    required bool allowFuzzy,
  }) {
    var total = 0.0;
    if (doc.normalized.contains(normalizedQuery)) {
      total += 200;
    }

    if (doc.words.isEmpty) return null;

    for (final token in queryTokens) {
      final tokenScore = _bestTokenScore(
        token,
        doc.normalized,
        doc.words,
        allowFuzzy: allowFuzzy,
      );
      if (tokenScore == null) return null;
      total += tokenScore;
    }

    total += 50 / (1 + doc.normalized.length / 80);
    return total;
  }

  /// Legacy API used by tests / callers without an index.
  static double? score(String haystack, String query, {bool allowFuzzy = true}) {
    return scoreDocument(
      SearchDocument.fromText(haystack),
      query,
      allowFuzzy: allowFuzzy,
    );
  }

  static double? _bestTokenScore(
    String token,
    String text,
    List<String> textWords, {
    required bool allowFuzzy,
  }) {
    if (text.contains(token)) {
      if (textWords.contains(token)) return 100;
      return 85;
    }

    if (!allowFuzzy) return null;

    final maxDist = maxDistanceFor(token.length);
    if (maxDist == 0) return null;

    final tokenStart = token.codeUnitAt(0);
    var best = maxDist + 1;
    for (final word in textWords) {
      if ((word.length - token.length).abs() > maxDist) continue;
      // Typos almost always keep the first letter — huge speed win.
      if (word.codeUnitAt(0) != tokenStart) continue;
      final d = levenshtein(token, word, maxDist);
      if (d < best) {
        best = d;
        if (best == 0) break;
      }
    }

    if (best > maxDist) return null;
    return 95 - best * 25;
  }

  /// Fast ranked search over a prebuilt index.
  static List<int> search({
    required VerseSearchIndex index,
    required String query,
    int? translationId,
    int limit = 50,
  }) {
    final trimmed = query.trim();
    if (trimmed.isEmpty || limit <= 0) return const [];

    final normalizedQuery = normalize(trimmed);
    final tokens = tokenize(normalizedQuery);
    if (tokens.isEmpty) return const [];

    final allowFuzzy = tokens.any((t) => t.length >= 4);

    // Phase 1: exact / substring only (cheap full scan).
    final exact = <({int i, double score})>[];
    for (var i = 0; i < index.docs.length; i++) {
      final doc = index.docs[i];
      if (translationId != null && doc.translationId != translationId) {
        continue;
      }
      final s = _scorePrepared(
        doc,
        normalizedQuery,
        tokens,
        allowFuzzy: false,
      );
      if (s == null) continue;
      exact.add((i: i, score: s));
    }
    exact.sort((a, b) => b.score.compareTo(a.score));
    if (exact.length >= limit || !allowFuzzy) {
      return exact.take(limit).map((e) => e.i).toList(growable: false);
    }

    // Phase 2: fuzzy only on prefix-candidate verses, fill remaining slots.
    final taken = exact.map((e) => e.i).toSet();
    final candidates = <int>{};
    for (final token in tokens) {
      if (maxDistanceFor(token.length) == 0) continue;
      final prefix = token.length >= 2 ? token.substring(0, 2) : token;
      final bucket = index.prefixIndex[prefix];
      if (bucket != null) candidates.addAll(bucket);
    }

    final fuzzy = <({int i, double score})>[];
    for (final i in candidates) {
      if (taken.contains(i)) continue;
      final doc = index.docs[i];
      if (translationId != null && doc.translationId != translationId) {
        continue;
      }
      final s = _scorePrepared(
        doc,
        normalizedQuery,
        tokens,
        allowFuzzy: true,
      );
      if (s == null) continue;
      fuzzy.add((i: i, score: s));
    }
    fuzzy.sort((a, b) => b.score.compareTo(a.score));

    final needed = limit - exact.length;
    final combined = [
      ...exact,
      ...fuzzy.take(needed),
    ];
    return combined.map((e) => e.i).toList(growable: false);
  }

  /// Levenshtein distance, capped early when exceeding [maxDistance].
  static int levenshtein(String a, String b, [int? maxDistance]) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    final maxD = maxDistance ?? (a.length > b.length ? a.length : b.length);
    if ((a.length - b.length).abs() > maxD) return maxD + 1;

    if (a.length > b.length) {
      final tmp = a;
      a = b;
      b = tmp;
    }

    var prev = List<int>.generate(a.length + 1, (i) => i);
    var curr = List<int>.filled(a.length + 1, 0);

    for (var j = 1; j <= b.length; j++) {
      curr[0] = j;
      var rowMin = curr[0];
      final bj = b.codeUnitAt(j - 1);
      for (var i = 1; i <= a.length; i++) {
        final cost = a.codeUnitAt(i - 1) == bj ? 0 : 1;
        final del = prev[i] + 1;
        final ins = curr[i - 1] + 1;
        final sub = prev[i - 1] + cost;
        var v = del < ins ? del : ins;
        if (sub < v) v = sub;
        curr[i] = v;
        if (v < rowMin) rowMin = v;
      }
      if (rowMin > maxD) return maxD + 1;
      final swap = prev;
      prev = curr;
      curr = swap;
    }
    return prev[a.length];
  }

  /// Ranges in the original [text] to highlight for [query].
  static List<({int start, int end})> highlightRanges(
    String text,
    String query,
  ) {
    final ranges = <({int start, int end})>[];
    final queryTokens = tokenize(query);
    if (queryTokens.isEmpty) return ranges;

    final lower = normalize(text);
    final occupied = List<bool>.filled(text.length, false);

    void mark(int start, int end) {
      if (start < 0 || end > text.length || start >= end) return;
      for (var i = start; i < end; i++) {
        if (occupied[i]) return;
      }
      for (var i = start; i < end; i++) {
        occupied[i] = true;
      }
      ranges.add((start: start, end: end));
    }

    for (final token in queryTokens) {
      var from = 0;
      while (true) {
        final index = lower.indexOf(token, from);
        if (index == -1) break;
        mark(index, index + token.length);
        from = index + token.length;
      }
    }

    final wordMatches = RegExp(r'[A-Za-zА-Яа-яЁё0-9]+').allMatches(text);
    for (final token in queryTokens) {
      if (lower.contains(token)) continue;
      final maxDist = maxDistanceFor(token.length);
      if (maxDist == 0) continue;
      final tokenStart = token.isEmpty ? 0 : token.codeUnitAt(0);

      Match? bestMatch;
      var bestDist = maxDist + 1;
      for (final m in wordMatches) {
        final word = normalize(m.group(0)!);
        if ((word.length - token.length).abs() > maxDist) continue;
        if (word.codeUnitAt(0) != tokenStart) continue;
        final d = levenshtein(token, word, maxDist);
        if (d < bestDist) {
          bestDist = d;
          bestMatch = m;
          if (d == 0) break;
        }
      }
      if (bestMatch != null && bestDist <= maxDist) {
        mark(bestMatch.start, bestMatch.end);
      }
    }

    ranges.sort((a, b) => a.start.compareTo(b.start));
    return ranges;
  }
}

/// Pre-normalized verse document for fast scoring.
class SearchDocument {
  final String normalized;
  final List<String> words;
  final int translationId;
  final Map<String, dynamic> verse;

  const SearchDocument({
    required this.normalized,
    required this.words,
    required this.translationId,
    required this.verse,
  });

  factory SearchDocument.fromVerseMap(Map<String, dynamic> verse) {
    final text = verse['text'] as String? ?? '';
    final normalized = TextSearch.normalize(text);
    return SearchDocument(
      normalized: normalized,
      words: TextSearch.tokenize(normalized),
      translationId: (verse['translation_id'] as int?) ?? 1,
      verse: verse,
    );
  }

  factory SearchDocument.fromText(String text) {
    final normalized = TextSearch.normalize(text);
    return SearchDocument(
      normalized: normalized,
      words: TextSearch.tokenize(normalized),
      translationId: 1,
      verse: const {},
    );
  }
}

/// In-memory search index with 2-char prefix buckets for fuzzy candidates.
class VerseSearchIndex {
  final List<SearchDocument> docs;
  final Map<String, List<int>> prefixIndex;

  const VerseSearchIndex({
    required this.docs,
    required this.prefixIndex,
  });

  factory VerseSearchIndex.build(List<Map<String, dynamic>> verses) {
    final docs = <SearchDocument>[];
    final prefixIndex = <String, List<int>>{};

    for (var i = 0; i < verses.length; i++) {
      final doc = SearchDocument.fromVerseMap(verses[i]);
      docs.add(doc);
      for (final word in doc.words) {
        if (word.isEmpty) continue;
        final prefix = word.length >= 2 ? word.substring(0, 2) : word;
        (prefixIndex[prefix] ??= <int>[]).add(i);
      }
    }

    final uniquePrefix = <String, List<int>>{
      for (final entry in prefixIndex.entries)
        entry.key: entry.value.toSet().toList(growable: false),
    };

    return VerseSearchIndex(
      docs: List.unmodifiable(docs),
      prefixIndex: uniquePrefix,
    );
  }
}
