import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/bookmark.dart';
import '../../data/repositories/bookmark_repository.dart';

final bookmarkRepositoryProvider = Provider<BookmarkRepository>((ref) {
  return BookmarkRepository();
});

final bookmarksProvider =
    StateNotifierProvider<BookmarksNotifier, BookmarksState>((ref) {
  return BookmarksNotifier(ref.read(bookmarkRepositoryProvider));
});

class BookmarksState {
  final List<Bookmark> bookmarks;
  final bool isLoading;
  final String? error;

  const BookmarksState({
    this.bookmarks = const [],
    this.isLoading = false,
    this.error,
  });

  BookmarksState copyWith({
    List<Bookmark>? bookmarks,
    bool? isLoading,
    String? error,
  }) {
    return BookmarksState(
      bookmarks: bookmarks ?? this.bookmarks,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  bool isBookmarkedAt({
    required int bookId,
    required int chapter,
    required int verse,
  }) {
    return bookmarks.any(
      (b) => b.bookId == bookId && b.chapter == chapter && b.verse == verse,
    );
  }

  Bookmark? bookmarkAt({
    required int bookId,
    required int chapter,
    required int verse,
  }) {
    for (final b in bookmarks) {
      if (b.bookId == bookId && b.chapter == chapter && b.verse == verse) {
        return b;
      }
    }
    return null;
  }
}

class BookmarksNotifier extends StateNotifier<BookmarksState> {
  final BookmarkRepository _repository;

  BookmarksNotifier(this._repository) : super(const BookmarksState()) {
    loadBookmarks();
  }

  Future<void> loadBookmarks() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final bookmarks = await _repository.getBookmarks();
      state = state.copyWith(bookmarks: bookmarks, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> addBookmark({
    required int bookId,
    required int chapter,
    required int verse,
    String? note,
  }) async {
    try {
      if (state.isBookmarkedAt(
        bookId: bookId,
        chapter: chapter,
        verse: verse,
      )) {
        return;
      }
      await _repository.addBookmark(
        bookId: bookId,
        chapter: chapter,
        verse: verse,
        note: note,
      );
      await loadBookmarks();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteBookmark(int id) async {
    try {
      await _repository.deleteBookmark(id);
      await loadBookmarks();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteBookmarkAt({
    required int bookId,
    required int chapter,
    required int verse,
  }) async {
    final bookmark = state.bookmarkAt(
      bookId: bookId,
      chapter: chapter,
      verse: verse,
    );
    if (bookmark?.id == null) return;
    await deleteBookmark(bookmark!.id!);
  }

  Future<void> updateBookmarkNote({
    required int id,
    required String note,
  }) async {
    try {
      await _repository.updateBookmarkNote(id: id, note: note);
      await loadBookmarks();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

/// Derived from [bookmarksProvider] so icons stay in sync after add/delete.
final verseBookmarkProvider =
    Provider.family<bool, ({int bookId, int chapter, int verse})>(
        (ref, params) {
  return ref.watch(bookmarksProvider).isBookmarkedAt(
        bookId: params.bookId,
        chapter: params.chapter,
        verse: params.verse,
      );
});
