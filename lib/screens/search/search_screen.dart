import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/movie.dart';
import '../../providers/search_provider.dart';
import '../../widgets/movie_grid_card.dart';
import '../../widgets/skeleton_widget.dart';
import '../../widgets/error_view.dart';
import '../detail/movie_detail_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(searchProvider.notifier).search(value);
    });
  }

  void _clearSearch() {
    _controller.clear();
    ref.read(searchProvider.notifier).clear();
  }

  void _goToDetail(Movie movie) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => MovieDetailScreen(movie: movie),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(72),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _controller,
              onChanged: _onSearchChanged,
              autofocus: false,
              textInputAction: TextInputAction.search,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search movies…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _clearSearch,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
      body: _buildBody(searchState),
    );
  }

  Widget _buildBody(SearchState state) {
    // Idle — show popular search hints
    if (state.isIdle) {
      return const _SearchIdleView();
    }

    // Loading first page
    if (state.isLoading) {
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.55,
        ),
        itemCount: 12,
        itemBuilder: (_, __) => const MovieGridSkeleton(),
      );
    }

    // Error
    if (state.error != null) {
      return AppErrorView(
        message: state.error!,
        onRetry: () => ref.read(searchProvider.notifier).search(_controller.text),
      );
    }

    // Empty results
    if (state.isEmpty) {
      return const EmptyStateView(
        icon: Icons.search_off_rounded,
        title: 'No results found',
        subtitle: 'Try different keywords or check your spelling.',
      );
    }

    // Results grid with pagination
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollEndNotification &&
            notification.metrics.extentAfter < 300) {
          ref.read(searchProvider.notifier).loadMore();
        }
        return false;
      },
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.55,
        ),
        itemCount: state.results.length + (state.isLoadingMore ? 3 : 0),
        itemBuilder: (_, i) {
          if (i >= state.results.length) return const MovieGridSkeleton();
          final movie = state.results[i];
          return MovieGridCard(
            movie: movie,
            onTap: () => _goToDetail(movie),
          );
        },
      ),
    );
  }
}

// ─── Idle (no query) view ─────────────────────────────────────────────────

class _SearchIdleView extends StatelessWidget {
  const _SearchIdleView();

  static const _suggestions = [
    'Inception', 'Avatar', 'Dune', 'Interstellar',
    'The Dark Knight', 'Spider-Man', 'Iron Man', 'Avengers',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Popular Searches',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Colors.white54,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _suggestions
                .map((s) => _SuggestionChip(label: s))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _SuggestionChip extends ConsumerWidget {
  final String label;

  const _SuggestionChip({required this.label});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ActionChip(
      label: Text(label),
      onPressed: () {
        // This would need a callback to the parent to write to the text field
        ref.read(searchProvider.notifier).search(label);
      },
      backgroundColor: const Color(0xFF1E1E2E),
      labelStyle: const TextStyle(color: Colors.white70, fontSize: 13),
      side: const BorderSide(color: Colors.white12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
