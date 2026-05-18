import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_constants.dart';

part 'movie.g.dart';

/// Core movie model used throughout the app.
/// Annotated with Hive for local favorites storage.
@HiveType(typeId: AppConstants.movieTypeId)
class Movie extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? posterPath;

  @HiveField(3)
  final String? backdropPath;

  @HiveField(4)
  final String overview;

  @HiveField(5)
  final double voteAverage;

  @HiveField(6)
  final String? releaseDate;

  @HiveField(7)
  final List<int> genreIds;

  @HiveField(8)
  final double popularity;

  Movie({
    required this.id,
    required this.title,
    required this.posterPath,
    required this.backdropPath,
    required this.overview,
    required this.voteAverage,
    required this.releaseDate,
    required this.genreIds,
    required this.popularity,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] as int,
      title: (json['title'] ?? json['name'] ?? '') as String,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      overview: (json['overview'] ?? '') as String,
      voteAverage: (json['vote_average'] ?? 0.0).toDouble(),
      releaseDate: (json['release_date'] ?? json['first_air_date']) as String?,
      genreIds: List<int>.from(json['genre_ids'] ?? []),
      popularity: (json['popularity'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'poster_path': posterPath,
      'backdrop_path': backdropPath,
      'overview': overview,
      'vote_average': voteAverage,
      'release_date': releaseDate,
      'genre_ids': genreIds,
      'popularity': popularity,
    };
  }

  String get posterUrl =>
      posterPath != null ? '${AppConstants.posterSizeW342}$posterPath' : '';

  String get posterUrlLarge =>
      posterPath != null ? '${AppConstants.posterSizeW500}$posterPath' : '';

  String get backdropUrl =>
      backdropPath != null ? '${AppConstants.backdropSizeW780}$backdropPath' : '';

  String get releaseYear {
    if (releaseDate == null || releaseDate!.isEmpty) return 'N/A';
    return releaseDate!.substring(0, 4);
  }

  String get ratingFormatted => voteAverage.toStringAsFixed(1);

  @override
  bool operator ==(Object other) => other is Movie && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
