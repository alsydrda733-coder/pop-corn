import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/movie_detail.dart';
import '../../data/models/cast.dart';
import '../../data/models/video.dart';

import 'movie_providers.dart';

// ─── Movie Detail ─────────────────────────────────────────────────────────

/// Fetches full movie details by ID. Cached via Riverpod's family.
final movieDetailProvider =
    FutureProvider.family<MovieDetail, int>((ref, movieId) async {
  final api = ref.watch(apiServiceProvider);
  return api.getMovieDetail(movieId);
});

// ─── Movie Credits ────────────────────────────────────────────────────────

/// Fetches cast list for a movie by ID.
final movieCreditsProvider =
    FutureProvider.family<List<Cast>, int>((ref, movieId) async {
  final api = ref.watch(apiServiceProvider);
  return api.getMovieCredits(movieId);
});

// ─── Movie Videos ─────────────────────────────────────────────────────────

/// Fetches YouTube trailers for a movie by ID.
final movieVideosProvider =
    FutureProvider.family<List<Video>, int>((ref, movieId) async {
  final api = ref.watch(apiServiceProvider);
  return api.getMovieVideos(movieId);
});
