import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../shared/models/movie_summary.dart';
import '../../data/repositories/discover_repository.dart';
import '../bloc/discover_bloc.dart';
import 'featured_movie_card.dart';
import 'watchlist_aware_movie_card.dart';

class DiscoverLoadedSlivers extends StatelessWidget {
  const DiscoverLoadedSlivers({
    super.key,
    required this.state,
    required this.exploreVisibleLimit,
    required this.gridColumnsForWidth,
    required this.onMovieTap,
    required this.onLoadMore,
  });

  final DiscoverState state;
  final int exploreVisibleLimit;
  final int Function(double width) gridColumnsForWidth;
  final void Function(MovieSummary movie, {String? heroTag}) onMovieTap;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final movies = state.movies;
    final showFeaturedAndCarousel = !state.isSearching && movies.length > 4;

    final featuredMovie = showFeaturedAndCarousel ? movies.first : null;
    final carouselMovies = showFeaturedAndCarousel
        ? movies.skip(1).take(5).toList()
        : const <MovieSummary>[];
    final allGridMovies = showFeaturedAndCarousel
        ? movies.skip(6).toList()
        : movies;
    final gridMovies = allGridMovies.take(exploreVisibleLimit).toList();
    final hasBufferedOrMore =
        state.hasMore || allGridMovies.length > gridMovies.length;

    String? activeGenreLabel;
    if (state.selectedGenreId != null) {
      for (final g in DiscoverGenre.defaults) {
        if (g.id == state.selectedGenreId) {
          activeGenreLabel = g.label;
          break;
        }
      }
    }
    final baseHeading = state.selectedCategory == DiscoverCategory.anime
        ? (state.animeFilter == AnimeMediaFilter.all
              ? 'Popular Anime'
              : 'Anime ${state.animeFilter.label}')
        : '${state.selectedCategory.label} Now';
    final carouselHeading = activeGenreLabel != null
        ? '$baseHeading · $activeGenreLabel'
        : baseHeading;

    final isWide =
        MediaQuery.sizeOf(context).width >= AppConstants.tabletBreakpoint;
    final horizontalPad = isWide ? 20.0 : 14.0;
    final bottomPad = MediaQuery.paddingOf(context).bottom + 16;

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(horizontalPad, 16, horizontalPad, bottomPad),
      sliver: SliverMainAxisGroup(
        slivers: [
          if (featuredMovie != null || carouselMovies.isNotEmpty)
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (featuredMovie != null) ...[
                    RepaintBoundary(
                      child: FeaturedMovieCard(
                        movie: featuredMovie,
                        height: isWide ? 270 : 176,
                        onTap: () => onMovieTap(featuredMovie),
                      ),
                    ),
                    SizedBox(height: isWide ? 24 : 18),
                  ],
                  if (carouselMovies.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            carouselHeading,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Top ${carouselMovies.length} · ${movies.length} titles',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: isWide ? 235 : 196,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: carouselMovies.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(width: isWide ? 14 : 10),
                        itemBuilder: (context, index) {
                          final movie = carouselMovies[index];
                          final heroTag = 'discover-carousel-${movie.mediaKey}';
                          return WatchlistAwareMovieCard(
                            movie: movie,
                            width: isWide ? 132 : 108,
                            heroTag: heroTag,
                            onTap: () => onMovieTap(movie, heroTag: heroTag),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: isWide ? 24 : 18),
                  ],
                ],
              ),
            ),
          if (gridMovies.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      state.isSearching
                          ? 'Search Results (${movies.length})'
                          : 'Explore More',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (!state.isSearching)
                      Text(
                        'Highest Rated',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.khakiBeige,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverLayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = gridColumnsForWidth(
                  constraints.crossAxisExtent,
                );
                return SliverGrid.builder(
                  itemCount: gridMovies.length,
                  addAutomaticKeepAlives: false,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: isWide ? 14 : 10,
                    mainAxisSpacing: isWide ? 18 : 14,
                    childAspectRatio: isWide ? 0.57 : 0.55,
                  ),
                  itemBuilder: (context, index) {
                    final movie = gridMovies[index];
                    final heroTag = 'discover-grid-${movie.mediaKey}';
                    return WatchlistAwareMovieCard(
                      movie: movie,
                      heroTag: heroTag,
                      onTap: () => onMovieTap(movie, heroTag: heroTag),
                    );
                  },
                );
              },
            ),
          ],
          if ((state.errorMessage != null && movies.isNotEmpty) ||
              state.isLoadingMore ||
              (hasBufferedOrMore && gridMovies.length >= exploreVisibleLimit))
            SliverLayoutBuilder(
              builder: (context, constraints) {
                final columns = gridColumnsForWidth(
                  constraints.crossAxisExtent,
                );
                final showLoadMoreButton =
                    !state.isLoadingMore &&
                    hasBufferedOrMore &&
                    gridMovies.length >= exploreVisibleLimit;
                return SliverToBoxAdapter(
                  child: Column(
                    children: [
                      if (state.errorMessage != null && movies.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          state.errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: onLoadMore,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.pacificBlue,
                            side: const BorderSide(
                              color: AppColors.pacificBlue,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Retry Loading More'),
                        ),
                      ],
                      if (state.isLoadingMore) ...[
                        const SizedBox(height: 18),
                        DiscoverGridLazyRowSkeleton(
                          columns: columns,
                          spacing: isWide ? 14 : 10,
                          aspectRatio: isWide ? 0.57 : 0.55,
                        ),
                      ] else if (showLoadMoreButton) ...[
                        const SizedBox(height: 22),
                        Center(
                          child: OutlinedButton.icon(
                            onPressed: onLoadMore,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.pacificBlue,
                              side: const BorderSide(
                                color: AppColors.pacificBlue,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            icon: const Icon(Icons.expand_more_rounded),
                            label: const Text(
                              'Load More Movies',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
