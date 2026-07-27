class Bookmark {
  final int? id;
  final int bookId;
  final int chapter;
  final int verse;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Bookmark({
    this.id,
    required this.bookId,
    required this.chapter,
    required this.verse,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      id: json['id'] as int?,
      bookId: json['book_id'] as int,
      chapter: json['chapter'] as int,
      verse: json['verse'] as int,
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_id': bookId,
      'chapter': chapter,
      'verse': verse,
      'note': note,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Bookmark copyWith({
    int? id,
    int? bookId,
    int? chapter,
    int? verse,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Bookmark(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      chapter: chapter ?? this.chapter,
      verse: verse ?? this.verse,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get reference => '$bookId $chapter:$verse';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Bookmark &&
        other.id == id &&
        other.bookId == bookId &&
        other.chapter == chapter &&
        other.verse == verse &&
        other.note == note;
  }

  @override
  int get hashCode => Object.hash(id, bookId, chapter, verse, note);
}