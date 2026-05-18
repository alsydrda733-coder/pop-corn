/// Application-wide constants for the Movie Explorer app.
/// 
/// HOW TO USE:
/// 1. Get a free API key from https://www.themoviedb.org/settings/api
/// 2. Replace the empty string below with your TMDB v3 API key.
library;

class AppConstants {
  AppConstants._();

  // ─── TMDB API ─────────────────────────────────────────────────────────────

  /// Your TMDB v3 API Read Access Token (Bearer token) OR v3 API Key.
  /// Get one free at: https://www.themoviedb.org/settings/api
  static const String tmdbApiKey = 'cc6398d4a91585a07bc2214343daa06d';

  static const String tmdbBaseUrl = 'https://api.themoviedb.org/3';
  static const String tmdbImageBaseUrl = 'https://image.tmdb.org/t/p';

  // Image sizes
  static const String posterSizeW342 = '$tmdbImageBaseUrl/w342';
  static const String posterSizeW500 = '$tmdbImageBaseUrl/w500';
  static const String posterSizeOriginal = '$tmdbImageBaseUrl/original';
  static const String backdropSizeW780 = '$tmdbImageBaseUrl/w780';
  static const String backdropSizeOriginal = '$tmdbImageBaseUrl/original';
  static const String profileSizeW185 = '$tmdbImageBaseUrl/w185';

  // YouTube
  static const String youtubeBaseUrl = 'https://www.youtube.com/watch?v=';
  static const String youtubeThumbnailUrl = 'https://img.youtube.com/vi';

  // ─── Hive Boxes ───────────────────────────────────────────────────────────
  static const String favoritesBox = 'favorites_box';

  // ─── Hive Type IDs ────────────────────────────────────────────────────────
  static const int movieTypeId = 0;

  // ─── App Info ─────────────────────────────────────────────────────────────
  static const String appName = 'Movie Explorer';

  // ─── Pagination ───────────────────────────────────────────────────────────
  static const int defaultPage = 1;
}
