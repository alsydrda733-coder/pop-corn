import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/movie.dart';
import '../../data/services/favorites_service.dart';

// ─── Favorites Service Provider ───────────────────────────────────────────

final favoritesServiceProvider = Provider<FavoritesService>(
  (ref) => FavoritesService(),
);

// ─── Favorites State Notifier ─────────────────────────────────────────────

/// Manages the list of favorite movies backed by Hive storage.
class FavoritesNotifier extends StateNotifier<List<Movie>> {
  final FavoritesService _service;

  FavoritesNotifier(this._service) : super(_service.getFavorites());

  /// Adds a movie to favorites and refreshes state.
  Future<void> add(Movie movie) async {
    await _service.addFavorite(movie);
    state = _service.getFavorites();
  }

  /// Removes a movie from favorites by ID.
  Future<void> remove(int movieId) async {
    await _service.removeFavorite(movieId);
    state = _service.getFavorites();
  }

  /// Toggles favorite status and returns new isFavorite value.
  Future<bool> toggle(Movie movie) async {
    final isNowFavorite = await _service.toggleFavorite(movie);
    state = _service.getFavorites();
    return isNowFavorite;
  }

  /// Whether a movie is in the favorites list.
  bool isFavorite(int movieId) => _service.isFavorite(movieId);
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, List<Movie>>((ref) {
  return FavoritesNotifier(ref.watch(favoritesServiceProvider));
});

/// Convenience provider — checks if a specific movie is favorited.
final isFavoriteProvider = Provider.family<bool, int>((ref, movieId) {
  // Depend on the favorites list so this updates reactively
  ref.watch(favoritesProvider);
  return ref.read(favoritesProvider.notifier).isFavorite(movieId);
});
