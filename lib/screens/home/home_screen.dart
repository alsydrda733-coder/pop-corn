import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../data/models/movie.dart';
import '../../providers/movie_providers.dart';
import '../../widgets/movie_card.dart';
import '../../widgets/skeleton_widget.dart';
import '../../widgets/section_header.dart';
import '../../widgets/error_view.dart';
import '../../widgets/rating_badge.dart';
import '../detail/movie_detail_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final PageController _bannerController = PageController(viewportFraction: 0.88);
  int _currentBannerPage = 0;

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  void _goToDetail(Movie movie) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => MovieDetailScreen(movie: movie),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trendingState = ref.watch(trendingMoviesProvider);
    final popularState = ref.watch(popularMoviesProvider);
    final topRatedState = ref.watch(topRatedMoviesProvider);

    return Scaffold(
      body: RefreshIndicator(
        color: Theme.of(context).colorScheme.primary,
        backgroundColor: const Color(0xFF12121A),
        onRefresh: () async {
          ref.read(trendingMoviesProvider.notifier).loadInitial();
          ref.read(popularMoviesProvider.notifier).loadInitial();
          ref.read(topRatedMoviesProvider.notifier).loadInitial();
          await Future.delayed(const Duration(milliseconds: 800));
        },
        child: CustomScrollView(
          slivers: [
            // ── App Bar ─────────────────────────────────────────────
            SliverAppBar(
              floating: true,
              snap: true,
              title: Row(
                children: [
                  Icon(
                    Icons.local_movies_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 26,
                  ),
                  const SizedBox(width: 8),
                  const Text('Movie Explorer'),
                ],
              ),
            ),

            // ── Trending Banner ──────────────────────────────────────
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: '🔥 Trending This Week'),
                  SizedBox(
                    height: 240,
                    child: trendingState.isLoading
                        ? ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: 3,
                            itemBuilder: (_, __) => const TrendingBannerSkeleton(),
                          )
                        : trendingState.error != null
                            ? AppErrorView(
                                message: trendingState.error!,
                                onRetry: () => ref
                                    .read(trendingMoviesProvider.notifier)
                                    .loadInitial(),
                              )
                            : PageView.builder(
                                controller: _bannerController,
                                itemCount: trendingState.movies.take(10).length,
                                onPageChanged: (i) =>
                                    setState(() => _currentBannerPage = i),
                                itemBuilder: (_, index) {
                                  final movie = trendingState.movies[index];
                                  return _TrendingBannerCard(
                                    movie: movie,
                                    onTap: () => _goToDetail(movie),
                                  );
                                },
                              ),
                  ),
                  // Page indicator dots
                  if (!trendingState.isLoading && trendingState.error == null)
                    _PageIndicator(
                      count: trendingState.movies.take(10).length,
                      current: _currentBannerPage,
                    ),
                ],
              ),
            ),

            // ── Popular Movies ───────────────────────────────────────
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: '🎬 Popular Movies'),
                  SizedBox(
                    height: 280,
                    child: popularState.isLoading
                        ? ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: 5,
                            itemBuilder: (_, __) => const MovieCardSkeleton(),
                          )
                        : popularState.error != null
                            ? AppErrorView(
                                message: popularState.error!,
                                onRetry: () => ref
                                    .read(popularMoviesProvider.notifier)
                                    .loadInitial(),
                              )
                            : NotificationListener<ScrollNotification>(
                                onNotification: (n) {
                                  if (n is ScrollEndNotification &&
                                      n.metrics.extentAfter < 200) {
                                    ref
                                        .read(popularMoviesProvider.notifier)
                                        .loadMore();
                                  }
                                  return false;
                                },
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  itemCount: popularState.movies.length +
                                      (popularState.isLoadingMore ? 1 : 0),
                                  itemBuilder: (_, i) {
                                    if (i == popularState.movies.length) {
                                      return const Padding(
                                        padding:
                                            EdgeInsets.only(right: 20),
                                        child: MovieCardSkeleton(),
                                      );
                                    }
                                    final movie = popularState.movies[i];
                                    return MovieCard(
                                      movie: movie,
                                      onTap: () => _goToDetail(movie),
                                    );
                                  },
                                ),
                              ),
                  ),
                ],
              ),
            ),

            // ── Top Rated Movies ─────────────────────────────────────
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: '⭐ Top Rated'),
                  SizedBox(
                    height: 280,
                    child: topRatedState.isLoading
                        ? ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: 5,
                            itemBuilder: (_, __) => const MovieCardSkeleton(),
                          )
                        : topRatedState.error != null
                            ? AppErrorView(
                                message: topRatedState.error!,
                                onRetry: () => ref
                                    .read(topRatedMoviesProvider.notifier)
                                    .loadInitial(),
                              )
                            : NotificationListener<ScrollNotification>(
                                onNotification: (n) {
                                  if (n is ScrollEndNotification &&
                                      n.metrics.extentAfter < 200) {
                                    ref
                                        .read(topRatedMoviesProvider.notifier)
                                        .loadMore();
                                  }
                                  return false;
                                },
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  itemCount: topRatedState.movies.length +
                                      (topRatedState.isLoadingMore ? 1 : 0),
                                  itemBuilder: (_, i) {
                                    if (i == topRatedState.movies.length) {
                                      return const Padding(
                                        padding: EdgeInsets.only(right: 20),
                                        child: MovieCardSkeleton(),
                                      );
                                    }
                                    final movie = topRatedState.movies[i];
                                    return MovieCard(
                                      movie: movie,
                                      onTap: () => _goToDetail(movie),
                                    );
                                  },
                                ),
                              ),
                  ),
                ],
              ),
            ),

            // Bottom padding
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

// ─── Trending Banner Card ──────────────────────────────────────────────────

class _TrendingBannerCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;

  const _TrendingBannerCard({required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Backdrop image
              Hero(
                tag: 'movie-poster-${movie.id}',
                child: movie.backdropPath != null
                    ? CachedNetworkImage(
                        imageUrl: movie.backdropUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          color: const Color(0xFF1E1E2E),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          color: const Color(0xFF1E1E2E),
                          child: const Icon(Icons.movie_outlined,
                              color: Colors.white24, size: 48),
                        ),
                      )
                    : Container(color: const Color(0xFF1E1E2E)),
              ),
              // Gradient overlay
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.85),
                    ],
                    stops: const [0.4, 1.0],
                  ),
                ),
              ),
              // Movie info
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        shadows: [
                          Shadow(blurRadius: 8, color: Colors.black54),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        RatingBadge(
                          rating: movie.voteAverage,
                          size: RatingBadgeSize.small,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          movie.releaseYear,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Page Indicator ────────────────────────────────────────────────────────

class _PageIndicator extends StatelessWidget {
  final int count;
  final int current;

  const _PageIndicator({required this.count, required this.current});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(count, (i) {
          final isActive = i == current;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: isActive ? 20 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: isActive
                  ? Theme.of(context).colorScheme.primary
                  : Colors.white24,
              borderRadius: BorderRadius.circular(3),
            ),
          );
        }),
      ),
    );
  }
}
