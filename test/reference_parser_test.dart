import 'package:flutter_test/flutter_test.dart';
import 'package:bibble/core/utils/reference_parser.dart';

void main() {
  group('ReferenceParser.parse', () {
    test('parses common abbreviations', () {
      final byt = ReferenceParser.parse('Быт 4:3');
      expect(byt, isNotNull);
      expect(byt!.bookId, 1);
      expect(byt.chapter, 4);
      expect(byt.verse, 3);

      final josh = ReferenceParser.parse('ИсНав 4:4');
      expect(josh, isNotNull);
      expect(josh!.bookId, 6);
      expect(josh.chapter, 4);
      expect(josh.verse, 4);

      final ps = ReferenceParser.parse('Пс 140:1');
      expect(ps, isNotNull);
      expect(ps!.bookId, 19);
      expect(ps.chapter, 140);
      expect(ps.verse, 1);

      final psalm = ReferenceParser.parse('Псалом 140:1');
      expect(psalm, isNotNull);
      expect(psalm!.bookId, 19);
      expect(psalm.chapter, 140);
      expect(psalm.verse, 1);
    });

    test('parses full book names and ranges', () {
      final gen = ReferenceParser.parse('Бытие 1:1');
      expect(gen!.bookId, 1);

      final range = ReferenceParser.parse('Ин 3:16-18');
      expect(range!.bookId, 43);
      expect(range.verse, 16);
      expect(range.endVerse, 18);
    });

    test('parses chapter-only as verse 1', () {
      final ch = ReferenceParser.parse('Быт 4');
      expect(ch!.bookId, 1);
      expect(ch.chapter, 4);
      expect(ch.verse, 1);
    });

    test('is case-insensitive and accepts dots', () {
      expect(ReferenceParser.parse('быт.4:3')!.bookId, 1);
      expect(ReferenceParser.parse('МФ 5:3')!.bookId, 40);
    });

    test('returns null for plain text', () {
      expect(ReferenceParser.parse('в начале сотворил'), isNull);
      expect(ReferenceParser.looksLikeReference('в начале сотворил'), isFalse);
    });
  });
}
