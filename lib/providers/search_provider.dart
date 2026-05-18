import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/movie.dart';

import '../../data/services/api_service.dart';
import 'movie_providers.dart';

// ─── Search Query ─────────────────────────────────────────────────────────

/// Holds the current search query string.
final searchQueryProvider = StateProvider<String>((ref) => '');

// ─── Search State ─────────────────────────────────────────────────────────

class SearchState {
  final List<Movie> results;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasNextPage;
  final int currentPage;
  final String query;
  final String? error;

  const SearchState({
    this.results = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasNextPage = false,
    this.currentPage = 1,
    this.query = '',
    this.error,
  });

  SearchState copyWith({
    List<Movie>? results,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasNextPage,
    int? currentPage,
    String? query,
    String? error,
  }) {
    return SearchState(
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      currentPage: currentPage ?? this.currentPage,
      query: query ?? this.query,
      error: error,
    );
  }

  bool get isEmpty => !isLoading && results.isEmpty && query.isNotEmpty;
  bool get isIdle => query.isEmpty;
}

// ─── Search Notifier ──────────────────────────────────────────────────────

class SearchNotifier extends StateNotifier<SearchState> {
  final ApiService _api;

  SearchNotifier(this._api) : super(const SearchState());

  /// Triggered when the query changes (after debounce).
  Future<void> search(String query) async {
    final trimmed = query.trim();

    // Reset when query is cleared
    if (trimmed.isEmpty) {
      state = const SearchState();
      return;
    }

    // If same query, don't re-fetch
    if (trimmed == state.query && state.results.isNotEmpty) return;

    state = SearchState(isLoading: true, query: trimmed);
    try {
      final result = await _api.searchMovies(trimmed, page: 1);
      state = SearchState(
        results: result.results,
        isLoading: false,
        hasNextPage: result.hasNextPage,
        currentPage: 1,
        query: trimmed,
      );
    } catch (e) {
      state = SearchState(
        isLoading: false,
        query: trimmed,
        error: e.toString(),
      );
    }
  }

  /// Load next page for current query.
  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasNextPage || state.query.isEmpty) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.currentPage + 1;
      final result = await _api.searchMovies(state.query, page: nextPage);
      state = state.copyWith(
        results: [...state.results, ...result.results],
        isLoadingMore: false,
        hasNextPage: result.hasNextPage,
        currentPage: nextPage,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  void clear() {
    state = const SearchState();
  }
}

final searchProvider =
    StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  return SearchNotifier(ref.watch(apiServiceProvider));
});
