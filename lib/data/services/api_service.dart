import 'package:dio/dio.dart';
import '../models/movie.dart';
import '../models/movie_detail.dart';
import '../models/cast.dart';
import '../models/video.dart';
import '../models/paginated_response.dart';
import '../../core/constants/app_constants.dart';

/// TMDB REST API service using Dio HTTP client.
/// All endpoints documented at: https://developer.themoviedb.org/docs
class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.tmdbBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${AppConstants.tmdbApiKey}',
        },
        queryParameters: {
          // Fallback to query param key (v3 key style)
          if (!AppConstants.tmdbApiKey.startsWith('ey'))
            'api_key': AppConstants.tmdbApiKey,
        },
      ),
    );

    // Add logging interceptor in debug mode
    _dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: false,
      error: true,
    ));
  }

  // ─── Trending ─────────────────────────────────────────────────────────────

  /// Fetch trending movies for the week.
  Future<PaginatedResponse<Movie>> getTrending({int page = 1}) async {
    final response = await _dio.get(
      '/trending/movie/week',
      queryParameters: {'page': page},
    );
    return PaginatedResponse.fromJson(
      response.data as Map<String, dynamic>,
      Movie.fromJson,
    );
  }

  // ─── Popular ──────────────────────────────────────────────────────────────

  /// Fetch popular movies.
  Future<PaginatedResponse<Movie>> getPopular({int page = 1}) async {
    final response = await _dio.get(
      '/movie/popular',
      queryParameters: {'page': page},
    );
    return PaginatedResponse.fromJson(
      response.data as Map<String, dynamic>,
      Movie.fromJson,
    );
  }

  // ─── Top Rated ────────────────────────────────────────────────────────────

  /// Fetch top-rated movies.
  Future<PaginatedResponse<Movie>> getTopRated({int page = 1}) async {
    final response = await _dio.get(
      '/movie/top_rated',
      queryParameters: {'page': page},
    );
    return PaginatedResponse.fromJson(
      response.data as Map<String, dynamic>,
      Movie.fromJson,
    );
  }

  // ─── Now Playing ──────────────────────────────────────────────────────────

  /// Fetch movies currently playing in theaters.
  Future<PaginatedResponse<Movie>> getNowPlaying({int page = 1}) async {
    final response = await _dio.get(
      '/movie/now_playing',
      queryParameters: {'page': page},
    );
    return PaginatedResponse.fromJson(
      response.data as Map<String, dynamic>,
      Movie.fromJson,
    );
  }

  // ─── Search ───────────────────────────────────────────────────────────────

  /// Search movies by query string.
  Future<PaginatedResponse<Movie>> searchMovies(
    String query, {
    int page = 1,
  }) async {
    final response = await _dio.get(
      '/search/movie',
      queryParameters: {'query': query, 'page': page},
    );
    return PaginatedResponse.fromJson(
      response.data as Map<String, dynamic>,
      Movie.fromJson,
    );
  }

  // ─── Movie Detail ─────────────────────────────────────────────────────────

  /// Fetch full movie details by ID.
  Future<MovieDetail> getMovieDetail(int movieId) async {
    final response = await _dio.get('/movie/$movieId');
    return MovieDetail.fromJson(response.data as Map<String, dynamic>);
  }

  // ─── Credits (Cast) ───────────────────────────────────────────────────────

  /// Fetch up to 20 cast members for a movie.
  Future<List<Cast>> getMovieCredits(int movieId) async {
    final response = await _dio.get('/movie/$movieId/credits');
    final data = response.data as Map<String, dynamic>;
    final cast = (data['cast'] as List<dynamic>? ?? [])
        .map((e) => Cast.fromJson(e as Map<String, dynamic>))
        .toList();
    // Only show top 20 cast members
    return cast.take(20).toList();
  }

  // ─── Videos (Trailers) ────────────────────────────────────────────────────

  /// Fetch trailer videos for a movie. Returns YouTube trailers only.
  Future<List<Video>> getMovieVideos(int movieId) async {
    final response = await _dio.get('/movie/$movieId/videos');
    final data = response.data as Map<String, dynamic>;
    final videos = (data['results'] as List<dynamic>? ?? [])
        .map((e) => Video.fromJson(e as Map<String, dynamic>))
        .where((v) => v.isYoutubeTrailer)
        .toList();
    return videos;
  }
}
