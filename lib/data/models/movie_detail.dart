import '../../core/constants/app_constants.dart';

/// Genre data model
class Genre {
  final int id;
  final String name;

  const Genre({required this.id, required this.name});

  factory Genre.fromJson(Map<String, dynamic> json) {
    return Genre(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}

/// Production company
class ProductionCompany {
  final int id;
  final String name;
  final String? logoPath;

  const ProductionCompany({
    required this.id,
    required this.name,
    this.logoPath,
  });

  factory ProductionCompany.fromJson(Map<String, dynamic> json) {
    return ProductionCompany(
      id: json['id'] as int,
      name: json['name'] as String,
      logoPath: json['logo_path'] as String?,
    );
  }
}

/// Full movie details including genres, runtime, and status.
/// Fetched separately from the detail endpoint.
class MovieDetail {
  final int id;
  final String title;
  final String? posterPath;
  final String? backdropPath;
  final String overview;
  final double voteAverage;
  final int voteCount;
  final String? releaseDate;
  final int? runtime;
  final List<Genre> genres;
  final List<ProductionCompany> productionCompanies;
  final String? status;
  final String? tagline;
  final String? homepage;
  final int? budget;
  final int? revenue;
  final String? originalLanguage;

  const MovieDetail({
    required this.id,
    required this.title,
    this.posterPath,
    this.backdropPath,
    required this.overview,
    required this.voteAverage,
    required this.voteCount,
    this.releaseDate,
    this.runtime,
    required this.genres,
    required this.productionCompanies,
    this.status,
    this.tagline,
    this.homepage,
    this.budget,
    this.revenue,
    this.originalLanguage,
  });

  factory MovieDetail.fromJson(Map<String, dynamic> json) {
    return MovieDetail(
      id: json['id'] as int,
      title: (json['title'] ?? json['name'] ?? '') as String,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      overview: (json['overview'] ?? '') as String,
      voteAverage: (json['vote_average'] ?? 0.0).toDouble(),
      voteCount: (json['vote_count'] ?? 0) as int,
      releaseDate: json['release_date'] as String?,
      runtime: json['runtime'] as int?,
      genres: (json['genres'] as List<dynamic>?)
              ?.map((g) => Genre.fromJson(g as Map<String, dynamic>))
              .toList() ??
          [],
      productionCompanies:
          (json['production_companies'] as List<dynamic>?)
                  ?.map((c) => ProductionCompany.fromJson(c as Map<String, dynamic>))
                  .toList() ??
              [],
      status: json['status'] as String?,
      tagline: json['tagline'] as String?,
      homepage: json['homepage'] as String?,
      budget: json['budget'] as int?,
      revenue: json['revenue'] as int?,
      originalLanguage: json['original_language'] as String?,
    );
  }

  String get posterUrl =>
      posterPath != null ? '${AppConstants.posterSizeW500}$posterPath' : '';

  String get backdropUrl =>
      backdropPath != null ? '${AppConstants.backdropSizeOriginal}$backdropPath' : '';

  String get releaseYear {
    if (releaseDate == null || releaseDate!.isEmpty) return 'N/A';
    return releaseDate!.substring(0, 4);
  }

  String get ratingFormatted => voteAverage.toStringAsFixed(1);

  String get runtimeFormatted {
    if (runtime == null) return 'N/A';
    final h = runtime! ~/ 60;
    final m = runtime! % 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }
}
