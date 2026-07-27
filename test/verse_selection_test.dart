import 'package:flutter_test/flutter_test.dart';
import 'package:bibble/core/utils/verse_selection.dart';

void main() {
  group('VerseSelection.formatVerseSpan', () {
    test('formats single, range and mixed', () {
      expect(VerseSelection.formatVerseSpan([3]), '3');
      expect(VerseSelection.formatVerseSpan([1, 2, 3, 4, 5]), '1–5');
      expect(VerseSelection.formatVerseSpan([1, 3, 4, 8]), '1, 3–4, 8');
    });
  });

  group('VerseSelection.formatCopyText', () {
    test('includes book reference and numbered lines', () {
      final text = VerseSelection.formatCopyText(
        bookName: 'Бытие',
        chapter: 1,
        verses: const [
          (number: 1, text: 'В начале.'),
          (number: 2, text: 'Земля же была.'),
        ],
      );
      expect(text, contains('Бытие 1:1–2'));
      expect(text, contains('1 В начале.'));
      expect(text, contains('2 Земля же была.'));
    });
  });

  group('VerseSelection.rangeInclusive', () {
    test('works in both directions', () {
      expect(VerseSelection.rangeInclusive(3, 5), [3, 4, 5]);
      expect(VerseSelection.rangeInclusive(5, 3), [3, 4, 5]);
    });
  });
}
