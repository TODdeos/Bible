import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/verse.dart';
import '../../data/repositories/bible_repository.dart';
import 'reading_provider.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider<List<Verse>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return [];

  final repository = ref.read(bibleRepositoryProvider);
  final translationId =
      ref.watch(readingStateProvider).selectedTranslationIds.first;
  return await repository.searchVerses(
    query: query,
    translationId: translationId,
  );
});

final searchProvider =
    StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  return SearchNotifier(ref);
});

class SearchState {
  final String query;
  final List<Verse> results;
  final bool isLoading;
  final String? error;

  /// When false, search is limited to the active reading translation.
  final bool searchAllTranslations;

  const SearchState({
    this.query = '',
    this.results = const [],
    this.isLoading = false,
    this.error,
    this.searchAllTranslations = false,
  });

  SearchState copyWith({
    String? query,
    List<Verse>? results,
    bool? isLoading,
    String? error,
    bool? searchAllTranslations,
    bool clearError = false,
  }) {
    return SearchState(
      query: query ?? this.query,
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      searchAllTranslations:
          searchAllTranslations ?? this.searchAllTranslations,
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  final Ref _ref;
  Timer? _debounce;
  int _requestId = 0;

  SearchNotifier(this._ref) : super(const SearchState());

  BibleRepository get _repository => _ref.read(bibleRepositoryProvider);

  Future<void> search(String query) async {
    final trimmed = query.trim();
    _debounce?.cancel();

    if (trimmed.isEmpty) {
      _requestId++;
      state = SearchState(
        searchAllTranslations: state.searchAllTranslations,
      );
      return;
    }

    // Update query immediately, but don't spin the UI until search runs.
    state = state.copyWith(query: query, clearError: true);

    _debounce = Timer(const Duration(milliseconds: 380), () async {
      final id = ++_requestId;
      state = state.copyWith(isLoading: true);
      try {
        final translationId = state.searchAllTranslations
            ? null
            : _ref.read(readingStateProvider).selectedTranslationIds.first;
        final results = await _repository.searchVerses(
          query: trimmed,
          translationId: translationId,
        );
        if (id != _requestId) return;
        state = state.copyWith(
          results: results,
          isLoading: false,
          clearError: true,
        );
      } catch (e) {
        if (id != _requestId) return;
        state = state.copyWith(error: e.toString(), isLoading: false);
      }
    });
  }

  void setSearchAllTranslations(bool value) {
    if (state.searchAllTranslations == value) return;
    state = state.copyWith(searchAllTranslations: value);
    if (state.query.trim().isNotEmpty) {
      search(state.query);
    }
  }

  void clearSearch() {
    _debounce?.cancel();
    _requestId++;
    state = SearchState(
      searchAllTranslations: state.searchAllTranslations,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
