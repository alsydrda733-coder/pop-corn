import 'package:hive_flutter/hive_flutter.dart';
import '../models/movie.dart';
import '../../core/constants/app_constants.dart';


class FavoritesService {
  Box<Movie> get _box => Hive.box<Movie>(AppConstants.favoritesBox);


  List<Movie> getFavorites() {
    return _box.values.toList();
  }

  Future<void> addFavorite(Movie movie) async {
    await _box.put(movie.id.toString(), movie);
  }

  Future<void> removeFavorite(int movieId) async {
    await _box.delete(movieId.toString());
  }

  bool isFavorite(int movieId) {
    return _box.containsKey(movieId.toString());
  }

  Future<bool> toggleFavorite(Movie movie) async {
    if (isFavorite(movie.id)) {
      await removeFavorite(movie.id);
      return false;
    } else {
      await addFavorite(movie);
      return true;
    }
  }

  int get count => _box.length;
}
