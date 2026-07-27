import '../models/bookmark.dart';
import '../services/database_service.dart';

class BookmarkRepository {
  final DatabaseService _databaseService;

  BookmarkRepository({DatabaseService? databaseService})
      : _databaseService = databaseService ?? DatabaseService();

  Future<int> addBookmark({
    required int bookId,
    required int chapter,
    required int verse,
    String? note,
  }) async {
    final now = DateTime.now();
    final bookmark = Bookmark(
      bookId: bookId,
      chapter: chapter,
      verse: verse,
      note: note,
      createdAt: now,
      updatedAt: now,
    );
    return await _databaseService.insertBookmark(bookmark);
  }

  Future<List<Bookmark>> getBookmarks() async {
    return await _databaseService.getBookmarks();
  }

  Future<int> deleteBookmark(int id) async {
    return await _databaseService.deleteBookmark(id);
  }

  Future<int> updateBookmarkNote({
    required int id,
    required String note,
  }) async {
    final bookmarks = await getBookmarks();
    final bookmark = bookmarks.firstWhere((b) => b.id == id);
    final updatedBookmark = bookmark.copyWith(
      note: note,
      updatedAt: DateTime.now(),
    );
    return await _databaseService.updateBookmark(updatedBookmark);
  }

  Future<bool> isBookmarked({
    required int bookId,
    required int chapter,
    required int verse,
  }) async {
    final bookmarks = await getBookmarks();
    return bookmarks.any(
      (b) => b.bookId == bookId && b.chapter == chapter && b.verse == verse,
    );
  }

  Future<Bookmark?> getBookmark({
    required int bookId,
    required int chapter,
    required int verse,
  }) async {
    final bookmarks = await getBookmarks();
    try {
      return bookmarks.firstWhere(
        (b) => b.bookId == bookId && b.chapter == chapter && b.verse == verse,
      );
    } catch (_) {
      return null;
    }
  }
}