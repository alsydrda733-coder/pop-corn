class PaginatedResponse<T> {
  final int page;
  final List<T> results;
  final int totalPages;
  final int totalResults;

  const PaginatedResponse({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    return PaginatedResponse(
      page: (json['page'] ?? 1) as int,
      results: (json['results'] as List<dynamic>?)
              ?.map((e) => fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      totalPages: (json['total_pages'] ?? 1) as int,
      totalResults: (json['total_results'] ?? 0) as int,
    );
  }

  bool get hasNextPage => page < totalPages;
  bool get isEmpty => results.isEmpty;
}
