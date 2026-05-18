import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'rating_badge.dart';
import '../data/models/movie.dart';

/// Grid card for search results and favorites screens.
class MovieGridCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const MovieGridCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Poster ────────────────────────────────────────────────
          Expanded(
            child: Hero(
              tag: 'movie-poster-${movie.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    movie.posterPath != null
                        ? CachedNetworkImage(
                            imageUrl: movie.posterUrl,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              color: const Color(0xFF1E1E2E),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white24,
                                ),
                              ),
                            ),
                            errorWidget: (_, __, ___) => Container(
                              color: const Color(0xFF1E1E2E),
                              child: const Icon(Icons.movie_outlined,
                                  color: Colors.white24, size: 40),
                            ),
                          )
                        : Container(
                            color: const Color(0xFF1E1E2E),
                            child: const Icon(Icons.movie_outlined,
                                color: Colors.white24, size: 40),
                          ),
                    // Rating overlay badge
                    Positioned(
                      top: 8,
                      right: 8,
                      child: RatingBadge(
                        rating: movie.voteAverage,
                        size: RatingBadgeSize.small,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // ── Title ────────────────────────────────────────────────
          Text(
            movie.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontSize: 12,
                  height: 1.3,
                ),
          ),
          Text(
            movie.releaseYear,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white38,
                  fontSize: 11,
                ),
          ),
        ],
      ),
    );
  }
}
