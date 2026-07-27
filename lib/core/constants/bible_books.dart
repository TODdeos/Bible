class BibleBooks {
  static const List<Map<String, dynamic>> oldTestament = [
    // Пятикнижие (0)
    {'id': 1, 'name': 'Бытие', 'abbreviate': 'Быт', 'chapters_count': 50, 'testament': 0, 'category': 0},
    {'id': 2, 'name': 'Исход', 'abbreviate': 'Исх', 'chapters_count': 40, 'testament': 0, 'category': 0},
    {'id': 3, 'name': 'Левит', 'abbreviate': 'Лев', 'chapters_count': 27, 'testament': 0, 'category': 0},
    {'id': 4, 'name': 'Числа', 'abbreviate': 'Чис', 'chapters_count': 36, 'testament': 0, 'category': 0},
    {'id': 5, 'name': 'Второзаконие', 'abbreviate': 'Втор', 'chapters_count': 34, 'testament': 0, 'category': 0},

    // Исторические (1)
    {'id': 6, 'name': 'Иисус Навин', 'abbreviate': 'Нав', 'chapters_count': 24, 'testament': 0, 'category': 1},
    {'id': 7, 'name': 'Судей', 'abbreviate': 'Суд', 'chapters_count': 21, 'testament': 0, 'category': 1},
    {'id': 8, 'name': 'Руфь', 'abbreviate': 'Руф', 'chapters_count': 4, 'testament': 0, 'category': 1},
    {'id': 9, 'name': '1 Царств', 'abbreviate': '1Цар', 'chapters_count': 31, 'testament': 0, 'category': 1},
    {'id': 10, 'name': '2 Царств', 'abbreviate': '2Цар', 'chapters_count': 24, 'testament': 0, 'category': 1},
    {'id': 11, 'name': '3 Царств', 'abbreviate': '3Цар', 'chapters_count': 22, 'testament': 0, 'category': 1},
    {'id': 12, 'name': '4 Царств', 'abbreviate': '4Цар', 'chapters_count': 25, 'testament': 0, 'category': 1},
    {'id': 13, 'name': '1 Паралипоменон', 'abbreviate': '1Пар', 'chapters_count': 29, 'testament': 0, 'category': 1},
    {'id': 14, 'name': '2 Паралипоменон', 'abbreviate': '2Пар', 'chapters_count': 36, 'testament': 0, 'category': 1},
    {'id': 15, 'name': 'Ездр', 'abbreviate': 'Ездр', 'chapters_count': 10, 'testament': 0, 'category': 1},
    {'id': 16, 'name': 'Неемия', 'abbreviate': 'Неем', 'chapters_count': 13, 'testament': 0, 'category': 1},
    {'id': 17, 'name': 'Есфирь', 'abbreviate': 'Есф', 'chapters_count': 10, 'testament': 0, 'category': 1},

    // Учительные (2)
    {'id': 18, 'name': 'Иов', 'abbreviate': 'Иов', 'chapters_count': 42, 'testament': 0, 'category': 2},
    {'id': 19, 'name': 'Псалтирь', 'abbreviate': 'Пс', 'chapters_count': 150, 'testament': 0, 'category': 2},
    {'id': 20, 'name': 'Притчи', 'abbreviate': 'Притч', 'chapters_count': 31, 'testament': 0, 'category': 2},
    {'id': 21, 'name': 'Екклесиаст', 'abbreviate': 'Еккл', 'chapters_count': 12, 'testament': 0, 'category': 2},
    {'id': 22, 'name': 'Песнь Песней', 'abbreviate': 'Песн', 'chapters_count': 8, 'testament': 0, 'category': 2},

    // Пророческие (3)
    {'id': 23, 'name': 'Исаия', 'abbreviate': 'Ис', 'chapters_count': 66, 'testament': 0, 'category': 3},
    {'id': 24, 'name': 'Иеремия', 'abbreviate': 'Иер', 'chapters_count': 52, 'testament': 0, 'category': 3},
    {'id': 25, 'name': 'Плач Иеремии', 'abbreviate': 'Плач', 'chapters_count': 5, 'testament': 0, 'category': 3},
    {'id': 26, 'name': 'Иезекииль', 'abbreviate': 'Иез', 'chapters_count': 48, 'testament': 0, 'category': 3},
    // Synodal includes Susanna (13) and Bel (14); KJV/RBO stop at 12.
    {'id': 27, 'name': 'Даниил', 'abbreviate': 'Дан', 'chapters_count': 14, 'testament': 0, 'category': 3},
    {'id': 28, 'name': 'Осия', 'abbreviate': 'Ос', 'chapters_count': 14, 'testament': 0, 'category': 3},
    {'id': 29, 'name': 'Иоиль', 'abbreviate': 'Иоил', 'chapters_count': 3, 'testament': 0, 'category': 3},
    {'id': 30, 'name': 'Амос', 'abbreviate': 'Ам', 'chapters_count': 9, 'testament': 0, 'category': 3},
    {'id': 31, 'name': 'Авдий', 'abbreviate': 'Авд', 'chapters_count': 1, 'testament': 0, 'category': 3},
    {'id': 32, 'name': 'Иона', 'abbreviate': 'Иона', 'chapters_count': 4, 'testament': 0, 'category': 3},
    {'id': 33, 'name': 'Михей', 'abbreviate': 'Мих', 'chapters_count': 7, 'testament': 0, 'category': 3},
    {'id': 34, 'name': 'Наум', 'abbreviate': 'Наум', 'chapters_count': 3, 'testament': 0, 'category': 3},
    {'id': 35, 'name': 'Аввакум', 'abbreviate': 'Авв', 'chapters_count': 3, 'testament': 0, 'category': 3},
    {'id': 36, 'name': 'Софония', 'abbreviate': 'Соф', 'chapters_count': 3, 'testament': 0, 'category': 3},
    {'id': 37, 'name': 'Аггей', 'abbreviate': 'Агг', 'chapters_count': 2, 'testament': 0, 'category': 3},
    {'id': 38, 'name': 'Захария', 'abbreviate': 'Зах', 'chapters_count': 14, 'testament': 0, 'category': 3},
    {'id': 39, 'name': 'Малахия', 'abbreviate': 'Мал', 'chapters_count': 4, 'testament': 0, 'category': 3},
  ];

  static const List<Map<String, dynamic>> newTestament = [
    // Евангелия (4)
    {'id': 40, 'name': 'Матфей', 'abbreviate': 'Мф', 'chapters_count': 28, 'testament': 1, 'category': 4},
    {'id': 41, 'name': 'Марк', 'abbreviate': 'Мк', 'chapters_count': 16, 'testament': 1, 'category': 4},
    {'id': 42, 'name': 'Лука', 'abbreviate': 'Лк', 'chapters_count': 24, 'testament': 1, 'category': 4},
    {'id': 43, 'name': 'Иоанн', 'abbreviate': 'Ин', 'chapters_count': 21, 'testament': 1, 'category': 4},

    // Исторические (5)
    {'id': 44, 'name': 'Деяния', 'abbreviate': 'Деян', 'chapters_count': 28, 'testament': 1, 'category': 5},

    // Послания (6)
    {'id': 45, 'name': 'Послание к Римлянам', 'abbreviate': 'Рим', 'chapters_count': 16, 'testament': 1, 'category': 6},
    {'id': 46, 'name': '1 Коринфянам', 'abbreviate': '1Кор', 'chapters_count': 16, 'testament': 1, 'category': 6},
    {'id': 47, 'name': '2 Коринфянам', 'abbreviate': '2Кор', 'chapters_count': 13, 'testament': 1, 'category': 6},
    {'id': 48, 'name': 'Галатам', 'abbreviate': 'Гал', 'chapters_count': 6, 'testament': 1, 'category': 6},
    {'id': 49, 'name': 'Ефесянам', 'abbreviate': 'Еф', 'chapters_count': 6, 'testament': 1, 'category': 6},
    {'id': 50, 'name': 'Филиппийцам', 'abbreviate': 'Флп', 'chapters_count': 4, 'testament': 1, 'category': 6},
    {'id': 51, 'name': 'Колоссянам', 'abbreviate': 'Кол', 'chapters_count': 4, 'testament': 1, 'category': 6},
    {'id': 52, 'name': '1 Фессалоникийцам', 'abbreviate': '1Фес', 'chapters_count': 5, 'testament': 1, 'category': 6},
    {'id': 53, 'name': '2 Фессалоникийцам', 'abbreviate': '2Фес', 'chapters_count': 3, 'testament': 1, 'category': 6},
    {'id': 54, 'name': '1 Тимофею', 'abbreviate': '1Тим', 'chapters_count': 6, 'testament': 1, 'category': 6},
    {'id': 55, 'name': '2 Тимофею', 'abbreviate': '2Тим', 'chapters_count': 4, 'testament': 1, 'category': 6},
    {'id': 56, 'name': 'Титу', 'abbreviate': 'Тит', 'chapters_count': 3, 'testament': 1, 'category': 6},
    {'id': 57, 'name': 'Филимону', 'abbreviate': 'Флм', 'chapters_count': 1, 'testament': 1, 'category': 6},
    {'id': 58, 'name': 'Евреям', 'abbreviate': 'Евр', 'chapters_count': 13, 'testament': 1, 'category': 6},
    {'id': 59, 'name': 'Иакова', 'abbreviate': 'Иак', 'chapters_count': 5, 'testament': 1, 'category': 6},
    {'id': 60, 'name': '1 Петра', 'abbreviate': '1Пет', 'chapters_count': 5, 'testament': 1, 'category': 6},
    {'id': 61, 'name': '2 Петра', 'abbreviate': '2Пет', 'chapters_count': 3, 'testament': 1, 'category': 6},
    {'id': 62, 'name': '1 Иоанна', 'abbreviate': '1Ин', 'chapters_count': 5, 'testament': 1, 'category': 6},
    {'id': 63, 'name': '2 Иоанна', 'abbreviate': '2Ин', 'chapters_count': 1, 'testament': 1, 'category': 6},
    {'id': 64, 'name': '3 Иоанна', 'abbreviate': '3Ин', 'chapters_count': 1, 'testament': 1, 'category': 6},
    {'id': 65, 'name': 'Иуды', 'abbreviate': 'Иуд', 'chapters_count': 1, 'testament': 1, 'category': 6},

    // Пророческие (7)
    {'id': 66, 'name': 'Откровение', 'abbreviate': 'Откр', 'chapters_count': 22, 'testament': 1, 'category': 7},
  ];

  static const List<Map<String, dynamic>> allBooks = [...oldTestament, ...newTestament];

  static String bookName(int bookId) {
    for (final book in allBooks) {
      if (book['id'] == bookId) return book['name'] as String;
    }
    return '$bookId';
  }

  static Map<String, dynamic>? bookById(int bookId) {
    for (final book in allBooks) {
      if (book['id'] == bookId) return book;
    }
    return null;
  }

  static int chaptersCount(int bookId) {
    return bookById(bookId)?['chapters_count'] as int? ?? 1;
  }

  /// Index in [allBooks], or -1.
  static int indexOfBook(int bookId) {
    return allBooks.indexWhere((b) => b['id'] == bookId);
  }

  static String getCategoryName(int category) {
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