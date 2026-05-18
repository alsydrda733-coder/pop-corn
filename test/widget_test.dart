// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:signal_movie/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:signal_movie/data/services/favorites_service.dart';
import 'package:signal_movie/data/services/api_service.dart';
import 'package:signal_movie/providers/favorites_provider.dart';
import 'package:signal_movie/providers/movie_providers.dart';
import 'package:signal_movie/data/models/movie.dart';
import 'package:signal_movie/data/models/movie_detail.dart';
import 'package:signal_movie/data/models/cast.dart';
import 'package:signal_movie/data/models/video.dart';
import 'package:signal_movie/data/models/paginated_response.dart';

class MockFavoritesService implements FavoritesService {
  @override
  List<Movie> getFavorites() => [];
  @override
  Future<void> addFavorite(Movie movie) async {}
  @override
  Future<void> removeFavorite(int movieId) async {}
  @override
  bool isFavorite(int movieId) => false;
  @override
  Future<bool> toggleFavorite(Movie movie) async => true;
  @override
  int get count => 0;
}

class MockApiService implements ApiService {
  @override
  Future<PaginatedResponse<Movie>> getTrending({int page = 1}) async =>
      const PaginatedResponse(results: [], totalPages: 1, totalResults: 0, page: 1);

  @override
  Future<PaginatedResponse<Movie>> getPopular({int page = 1}) async =>
      const PaginatedResponse(results: [], totalPages: 1, totalResults: 0, page: 1);

  @override
  Future<PaginatedResponse<Movie>> getTopRated({int page = 1}) async =>
      const PaginatedResponse(results: [], totalPages: 1, totalResults: 0, page: 1);

  @override
  Future<PaginatedResponse<Movie>> getNowPlaying({int page = 1}) async =>
      const PaginatedResponse(results: [], totalPages: 1, totalResults: 0, page: 1);

  @override
  Future<PaginatedResponse<Movie>> searchMovies(String query, {int page = 1}) async =>
      const PaginatedResponse(results: [], totalPages: 1, totalResults: 0, page: 1);

  @override
  Future<MovieDetail> getMovieDetail(int movieId) async => throw UnimplementedError();

  @override
  Future<List<Cast>> getMovieCredits(int movieId) async => [];

  @override
  Future<List<Video>> getMovieVideos(int movieId) async => [];
}

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          favoritesServiceProvider.overrideWithValue(MockFavoritesService()),
          apiServiceProvider.overrideWithValue(MockApiService()),
        ],
        child: const MovieExplorerApp(),
      ),
    );

    // Wait for the app to settle
    await tester.pumpAndSettle();

    // Verify that the Home tab is present in the BottomNavigationBar.
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
  });
}
