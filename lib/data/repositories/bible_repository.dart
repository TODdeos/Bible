import '../models/book.dart';
import '../models/verse.dart';
import '../services/database_service.dart';

class BibleRepository {
  final DatabaseService _databaseService;

  BibleRepository({DatabaseService? databaseService})
      : _databaseService = databaseService ?? DatabaseService();

  // Books
  Future<List<Book>> getBooks() async {
    return await _databaseService.getBooks();
  }

  Future<Book?> getBookById(int id) async {
    return await _databaseService.getBookById(id);
  }

  Future<int> getChaptersCount({
    required int bookId,
    required int translationId,
  }) async {
    return _databaseService.getChaptersCount(
      bookId: bookId,
      translationId: translationId,
    );
  }

  Future<List<Book>> getBooksByTestament(int testament) async {
    final books = await getBooks();
    return books.where((book) => book.testament == testament).toList();
  }

  Future<List<BookCategory>> getBookCategories(int testament) async {
    final books = await getBooksByTestament(testament);
    final categoryMap = <int, List<Book>>{};

    for (final book in books) {
      categoryMap.putIfAbsent(book.category, () => []).add(book);
    }

    return categoryMap.entries.map((entry) {
      return BookCategory(
        id: entry.key,
        name: entry.value.first.categoryName,
        testament: testament,
      );
    }).toList();
  }

  // Translations
  Future<List<Map<String, dynamic>>> getTranslations() async {
    return await _databaseService.getTranslations();
  }

  // Verses
  Future<Chapter> getChapter({
    required int bookId,
    required int chapterNumber,
    required int translationId,
  }) async {
    final verses = await _databaseService.getVerses(
      bookId: bookId,
      chapter: chapterNumber,
      translationId: translationId,
    );

    return Chapter(
      bookId: bookId,
      chapterNumber: chapterNumber,
      verses: verses,
    );
  }

  Future<List<Verse>> getParallelVerses({
    required int bookId,
    required int chapter,
    required List<int> translationIds,
  }) async {
    return await _databaseService.getParallelVerses(
      bookId: bookId,
      chapter: chapter,
      translationIds: translationIds,
    );
  }

  // Search
  Future<List<Verse>> searchVerses({
    required String query,
    int? translationId,
    int limit = 50,
  }) async {
    return await _databaseService.searchVerses(
      query: query,
      translationId: translationId,
      limit: limit,
    );
  }

  // Reading History
  Future<void> addToHistory({
    required int bookId,
    required int chapter,
    required int verse,
    required int translationId,
  }) async {
    await _databaseService.addToHistory(
      bookId: bookId,
      chapter: chapter,
      verse: verse,
      translationId: translationId,
    );
  }

  Future<List<Map<String, dynamic>>> getReadingHistory({int limit = 10}) async {
    return await _databaseService.getReadingHistory(limit: limit);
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