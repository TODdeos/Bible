class Verse {
  final int id;
  final int bookId;
  final int chapter;
  final int verse;
  final String text;
  final int translationId;

  const Verse({
    required this.id,
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.text,
    required this.translationId,
  });

  factory Verse.fromJson(Map<String, dynamic> json) {
    return Verse(
      id: (json['id'] as int?) ??
          Object.hash(
            json['book_id'],
            json['chapter'],
            json['verse'],
            json['translation_id'],
          ),
      bookId: json['book_id'] as int,
      chapter: json['chapter'] as int,
      verse: json['verse'] as int,
      text: json['text'] as String,
      translationId: json['translation_id'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_id': bookId,
      'chapter': chapter,
      'verse': verse,
      'text': text,
      'translation_id': translationId,
    };
  }

  String get reference => '$bookId $chapter:$verse';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Verse &&
        other.id == id &&
        other.bookId == bookId &&
        other.chapter == chapter &&
        other.verse == verse &&
        other.text == text &&
        other.translationId == translationId;
  }

  @override
  int get hashCode => Object.hash(id, bookId, chapter, verse, text, translationId);
}

class Chapter {
  final int bookId;
  final int chapterNumber;
  final List<Verse> verses;

  const Chapter({
    required this.bookId,
    required this.chapterNumber,
    required this.verses,
  });

  int get verseCount => verses.length;
}