import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/movie.dart';
import '../../data/models/movie_detail.dart';
import '../../data/models/cast.dart';
import '../../providers/movie_detail_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../widgets/rating_badge.dart';

class MovieDetailScreen extends ConsumerWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(movieDetailProvider(movie.id));
    final creditsAsync = ref.watch(movieCreditsProvider(movie.id));
    final videosAsync = ref.watch(movieVideosProvider(movie.id));
    final isFav = ref.watch(isFavoriteProvider(movie.id));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Collapsing Backdrop App Bar ────────────────────────────
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            stretch: true,
            backgroundColor: const Color(0xFF0A0A0F),
            leading: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 18),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.blurBackground,
              ],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Backdrop
                  movie.backdropPath != null
                      ? CachedNetworkImage(
                          imageUrl: movie.backdropUrl,
                          fit: BoxFit.cover,
                        )
                      : Container(color: const Color(0xFF1E1E2E)),
                  // Gradient overlay
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xFF0A0A0F)],
                        stops: [0.5, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Movie Header (poster + title + meta) ───────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Floating poster
                  Hero(
                    tag: 'movie-poster-${movie.id}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 110,
                        height: 165,
                        child: movie.posterPath != null
                            ? CachedNetworkImage(
                                imageUrl: movie.posterUrlLarge,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: const Color(0xFF1E1E2E),
                                child: const Icon(Icons.movie_outlined,
                                    color: Colors.white24, size: 48),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movie.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        detailAsync.when(
                          data: (d) => _MetaRow(detail: d),
                          loading: () => _shimmerBox(80, 14),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                        const SizedBox(height: 10),
                        RatingBadge(
                          rating: movie.voteAverage,
                          size: RatingBadgeSize.medium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Genres ────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: detailAsync.when(
              data: (d) => d.genres.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: d.genres
                            .map((g) => Chip(label: Text(g.name)))
                            .toList(),
                      ),
                    )
                  : const SizedBox.shrink(),
              loading: () => const SizedBox(height: 14),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),

          // ── Overview ──────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Overview',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    movie.overview.isEmpty
                        ? 'No overview available.'
                        : movie.overview,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Trailer Button ────────────────────────────────────────
          SliverToBoxAdapter(
            child: videosAsync.when(
              data: (videos) {
                if (videos.isEmpty) return const SizedBox.shrink();
                final trailer = videos.first;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: _TrailerButton(
                    trailer: trailer,
                    thumbnailUrl: trailer.thumbnailUrl,
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),

          // ── Cast ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: creditsAsync.when(
              data: (cast) {
                if (cast.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                      child: Text(
                        'Cast',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 130,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: cast.length,
                        itemBuilder: (_, i) => _CastCard(cast: cast[i]),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),

      // ── Favorite FAB ───────────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await ref.read(favoritesProvider.notifier).toggle(movie);
        },
        backgroundColor: isFav
            ? Theme.of(context).colorScheme.primary
            : const Color(0xFF1E1E2E),
        foregroundColor: Colors.white,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Icon(
            isFav ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
            key: ValueKey(isFav),
          ),
        ),
        label: Text(isFav ? 'Saved' : 'Save'),
      ),
    );
  }

  Widget _shimmerBox(double w, double h) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

// ─── Meta Row (release date, runtime, language) ───────────────────────────

class _MetaRow extends StatelessWidget {
  final MovieDetail detail;
  const _MetaRow({required this.detail});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        if (detail.releaseDate?.isNotEmpty == true)
          _MetaChip(
            icon: Icons.calendar_today_outlined,
            label: detail.releaseYear,
          ),
        if (detail.runtime != null)
          _MetaChip(
            icon: Icons.access_time_rounded,
            label: detail.runtimeFormatted,
          ),
        if (detail.originalLanguage?.isNotEmpty == true)
          _MetaChip(
            icon: Icons.language_rounded,
            label: detail.originalLanguage!.toUpperCase(),
          ),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.white54),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 13),
        ),
      ],
    );
  }
}

// ─── Trailer Button ────────────────────────────────────────────────────────

class _TrailerButton extends StatelessWidget {
  final dynamic trailer;
  final String thumbnailUrl;

  const _TrailerButton({required this.trailer, required this.thumbnailUrl});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final url = Uri.parse(trailer.youtubeUrl);
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          alignment: Alignment.center,
          children: [
            CachedNetworkImage(
              imageUrl: thumbnailUrl,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                height: 180,
                color: const Color(0xFF1E1E2E),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(color: Colors.black45),
              child: SizedBox.expand(),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.9),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 36),
            ),
            const Positioned(
              bottom: 12,
              left: 14,
              child: Text(
                '▶  Watch Trailer',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  shadows: [Shadow(blurRadius: 8, color: Colors.black)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Cast Card ─────────────────────────────────────────────────────────────

class _CastCard extends StatelessWidget {
  final Cast cast;

  const _CastCard({required this.cast});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: cast.hasProfileImage
                ? CachedNetworkImage(
                    imageUrl: cast.profileUrl,
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _avatarPlaceholder(cast.name),
                  )
                : _avatarPlaceholder(cast.name),
          ),
          const SizedBox(height: 6),
          Text(
            cast.name,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            cast.character,
            maxLines: 1,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white38, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _avatarPlaceholder(String name) {
    return Container(
      width: 70,
      height: 70,
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E2E),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
