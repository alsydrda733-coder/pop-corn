import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/movie.dart';
import '../../data/models/paginated_response.dart';
import '../../data/services/api_service.dart';

// ─── API Service Provider ─────────────────────────────────────────────────

/// Singleton API service provider.
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

// ─── Movie List State ─────────────────────────────────────────────────────

/// Represents the state of a paginated movie list.
class MovieListState {
  final List<Movie> movies;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasNextPage;
  final int currentPage;
  final String? error;

  const MovieListState({
    this.movies = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasNextPage = true,
    this.currentPage = 1,
    this.error,
  });

  MovieListState copyWith({
    List<Movie>? movies,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasNextPage,
    int? currentPage,
    String? error,
  }) {
    return MovieListState(
      movies: movies ?? this.movies,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      currentPage: currentPage ?? this.currentPage,
      error: error,
    );
  }
}

// ─── Generic Paginated Movie Notifier ─────────────────────────────────────

/// Enum for selecting which TMDB movie feed to load.
enum MovieFeedType { trending, popular, topRated, nowPlaying }

/// Notifier that handles paginated movie list loading for a given feed type.
class MovieListNotifier extends StateNotifier<MovieListState> {
  final ApiService _api;
  final MovieFeedType _feedType;

  MovieListNotifier(this._api, this._feedType)
      : super(const MovieListState(isLoading: true)) {
    loadInitial();
  }

  /// Fetches the first page, replacing any existing data.
  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _fetch(page: 1);
      state = MovieListState(
        movies: result.results,
        isLoading: false,
        hasNextPage: result.hasNextPage,
        currentPage: 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Loads the next page and appends to the existing list.
  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasNextPage) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.currentPage + 1;
      final result = await _fetch(page: nextPage);
      state = state.copyWith(
        movies: [...state.movies, ...result.results],
        isLoadingMore: false,
        hasNextPage: result.hasNextPage,
        currentPage: nextPage,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  Future<PaginatedResponse<Movie>> _fetch({required int page}) {
    return switch (_feedType) {
      MovieFeedType.trending => _api.getTrending(page: page),
      MovieFeedType.popular => _api.getPopular(page: page),
      MovieFeedType.topRated => _api.getTopRated(page: page),
      MovieFeedType.nowPlaying => _api.getNowPlaying(page: page),
    };
  }
}

// ─── Concrete Feed Providers ──────────────────────────────────────────────

final trendingMoviesProvider =
    StateNotifierProvider<MovieListNotifier, MovieListState>((ref) {
  return MovieListNotifier(
    ref.watch(apiServiceProvider),
    MovieFeedType.trending,
  );
});

final popularMoviesProvider =
    StateNotifierProvider<MovieListNotifier, MovieListState>((ref) {
  return MovieListNotifier(
    ref.watch(apiServiceProvider),
    MovieFeedType.popular,
  );
});

final topRatedMoviesProvider =
    StateNotifierProvider<MovieListNotifier, MovieListState>((ref) {
  return MovieListNotifier(
    ref.watch(apiServiceProvider),
    MovieFeedType.topRated,
  );
});

final nowPlayingMoviesProvider =
    StateNotifierProvider<MovieListNotifier, MovieListState>((ref) {
  return MovieListNotifier(
    ref.watch(apiServiceProvider),
    MovieFeedType.nowPlaying,
  );
});
