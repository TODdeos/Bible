class Book {
  final int id;
  final String name;
  final String abbreviate;
  final int chaptersCount;
  final int testament; // 0 = Old Testament, 1 = New Testament
  final int category;

  const Book({
    required this.id,
    required this.name,
    required this.abbreviate,
    required this.chaptersCount,
    required this.testament,
    required this.category,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] as int,
      name: json['name'] as String,
      abbreviate: json['abbreviate'] as String,
      chaptersCount: json['chapters_count'] as int,
      testament: json['testament'] as int,
      category: json['category'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'abbreviate': abbreviate,
      'chapters_count': chaptersCount,
      'testament': testament,
      'category': category,
    };
  }

  Book copyWith({
    int? id,
    String? name,
    String? abbreviate,
    int? chaptersCount,
    int? testament,
    int? category,
  }) {
    return Book(
      id: id ?? this.id,
      name: name ?? this.name,
      abbreviate: abbreviate ?? this.abbreviate,
      chaptersCount: chaptersCount ?? this.chaptersCount,
      testament: testament ?? this.testament,
      category: category ?? this.category,
    );
  }

  String get testamentName => testament == 0 ? 'Ветхий Завет' : 'Новый Завет';

  String get categoryName {
    switch (category) {
      case 0:
        return 'Пятикнижие';
      case 1:
        return 'Исторические';
      case 2:
        return 'Учительные';
      case 3:
        return 'Пророческие';
      case 4:
        return 'Евангелия';
      case 5:
        return 'Исторические (НЗ)';
      case 6:
        return 'Послания';
      case 7:
        return 'Пророческие (НЗ)';
      default:
        return 'Другое';
    }
  }
}

class BookCategory {
  final int id;
  final String name;
  final int testament;

  const BookCategory({
    required this.id,
    required this.name,
    required this.testament,
  });
}

class Testament {
  final int id;
  final String name;

  const Testament({
    required this.id,
    required this.name,
  });

  static const oldTestament = Testament(id: 0, name: 'Ветхий Завет');
  static const newTestament = Testament(id: 1, name: 'Новый Завет');

  static const all = [oldTestament, newTestament];
}