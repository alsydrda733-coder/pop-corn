import '../../core/constants/app_constants.dart';

/// Cast member model from the TMDB credits endpoint.
class Cast {
  final int id;
  final String name;
  final String character;
  final String? profilePath;
  final int order;

  const Cast({
    required this.id,
    required this.name,
    required this.character,
    this.profilePath,
    required this.order,
  });

  factory Cast.fromJson(Map<String, dynamic> json) {
    return Cast(
      id: json['id'] as int,
      name: (json['name'] ?? '') as String,
      character: (json['character'] ?? '') as String,
      profilePath: json['profile_path'] as String?,
      order: (json['order'] ?? 0) as int,
    );
  }

  String get profileUrl =>
      profilePath != null ? '${AppConstants.profileSizeW185}$profilePath' : '';

  bool get hasProfileImage => profilePath != null;
}
