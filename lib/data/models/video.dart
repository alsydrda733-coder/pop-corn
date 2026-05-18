import '../../core/constants/app_constants.dart';

class Video {
  final String id;
  final String key;
  final String name;
  final String site;
  final String type;
  final bool official;

  const Video({
    required this.id,
    required this.key,
    required this.name,
    required this.site,
    required this.type,
    required this.official,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      id: (json['id'] ?? '') as String,
      key: (json['key'] ?? '') as String,
      name: (json['name'] ?? '') as String,
      site: (json['site'] ?? '') as String,
      type: (json['type'] ?? '') as String,
      official: (json['official'] ?? false) as bool,
    );
  }

  bool get isYoutubeTrailer =>
      site.toLowerCase() == 'youtube' && type.toLowerCase() == 'trailer';

  String get youtubeUrl => '${AppConstants.youtubeBaseUrl}$key';

  String get thumbnailUrl =>
      '${AppConstants.youtubeThumbnailUrl}/$key/hqdefault.jpg';
}
