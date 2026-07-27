import 'package:flutter_test/flutter_test.dart';
import 'package:bibble/core/utils/text_search.dart';

void main() {
  group('TextSearch.normalize', () {
    test('lowercases and maps ё to е', () {
      expect(TextSearch.normalize('Ёлка'), 'елка');
      expect(TextSearch.normalize('БОГ'), 'бог');
    });
  });

  group('TextSearch.score', () {
    const verse =
        'В начале сотворил Бог небо и землю.';

    test('is case-insensitive', () {
      expect(TextSearch.score(verse, 'БОГ'), isNotNull);
      expect(TextSearch.score(verse, 'бог'), isNotNull);
    });

    test('matches words in any order', () {
      final a = TextSearch.score(verse, 'бог сотворил');
      final b = TextSearch.score(verse, 'сотворил бог');
      expect(a, isNotNull);
      expect(b, isNotNull);
    });

    test('tolerates typos', () {
      // сотворил → сотворыл (1 edit)
      expect(TextSearch.score(verse, 'сотворыл'), isNotNull);
      // начале → начлае (transposition-ish / edits)
      expect(TextSearch.score(verse, 'начле'), isNotNull);
    });

    test('rejects unrelated query', () {
      expect(TextSearch.score(verse, 'апостол'), isNull);
    });

    test('ranks exact phrase higher than scrambled words', () {
      final phrase = TextSearch.score(verse, 'в начале сотворил')!;
      final loose = TextSearch.score(verse, 'землю бог')!;
      expect(phrase, greaterThan(loose));
    });
  });

  group('TextSearch.levenshtein', () {
    test('basic distances', () {
      expect(TextSearch.levenshtein('кот', 'кот'), 0);
      expect(TextSearch.levenshtein('кот', 'кит'), 1);
      expect(TextSearch.levenshtein('книга', 'книги'), 1);
    });
  });

  group('TextSearch.highlightRanges', () {
    test('finds case-insensitive spans', () {
      const text = 'В начале сотворил Бог небо';
      final ranges = TextSearch.highlightRanges(text, 'бог');
      expect(ranges, isNotEmpty);
      expect(text.substring(ranges.first.start, ranges.first.end), 'Бог');
    });
  });
}
