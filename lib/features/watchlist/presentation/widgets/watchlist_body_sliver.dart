import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/routing/movie_details_route.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../community/presentation/open_rate_review.dart';
import '../../data/models/watchlist_movie_model.dart';
import '../cubit/watchlist_cubit.dart';
import '../cubit/watchlist_state.dart';
import 'collection_picker_sheet.dart';
import 'watchlist_movie_tile.dart';

class WatchlistBodySliver extends StatelessWidget {
  const WatchlistBodySliver({
    super.key,
    required this.state,
    required this.activeMovies,
    required this.onExploreMovies,
    required this.searchController,
  });
  final WatchlistState state;
  final List<WatchlistMovieModel> activeMovies;
  final VoidCallback? onExploreMovies;
  final TextEditingController searchController;
  Future<void> _confirmRemove(
    BuildContext context,
    WatchlistMovieModel movie,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Remove Movie',
          style: TextStyle(color: AppColors.khakiBeige),
        ),
        content: Text(
          'Remove "${movie.title}" from your watchlist?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.textPrimary,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<WatchlistCubit>().removeFromWatchlist(
        movie.mediaKey,
        title: movie.title,
      );
    }
  }

  Future<void> _openReviewDialog(
    BuildContext context,
    WatchlistMovieModel movie,
  ) async {
    await openUnifiedRateReview(
      context,
      movie: movie.toMovieSummary(),
      runtimeMinutes: movie.runtimeMinutes,
      defaultPublishToCommunity: false,
    );
  }

  Future<void> _handleToggleStatus(
    BuildContext context,
    WatchlistMovieModel movie,
  ) async {
    final wasWatched = movie.isWatched;
    final saved = await context.read<WatchlistCubit>().toggleWatchedStatus(
      movie,
    );
    if (saved && !wasWatched && context.mounted) {
      await _openReviewDialog(context, movie);
    }
  }

  static void openDetails(
    BuildContext context,
    WatchlistMovieModel movie,
    String heroTag,
  ) {
    MovieDetailsRoute.push(
      context,
      movieId: movie.movieId,
      initialMovie: movie.toMovieSummary(),
      heroTag: heroTag,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bodyContext = context;
    if (state.status == WatchlistLoadStatus.loading ||
        state.status == WatchlistLoadStatus.initial) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: LoadingView(message: 'Syncing your watchlist...'),
      );
    }

    if (state.status == WatchlistLoadStatus.error) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorView(
          title: 'Watchlist Unavailable',
          onRetry: context.read<WatchlistCubit>().retry,
          message: state.errorMessage ?? 'Could not load your saved movies.',
        ),
      );
    }

    if (activeMovies.isEmpty) {
      if (state.searchQuery.trim().isNotEmpty) {
        return SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyStateView(
            icon: Icons.search_off_rounded,
            title: 'No matching movies',
            message:
                'No saved movies match "${state.searchQuery.trim()}" in this tab.',
            actionLabel: 'Clear Filter',
            onAction: () {
              searchController.clear();
              context.read<WatchlistCubit>().setSearchQuery('');
            },
          ),
        );
      }

      final isWantToWatch =
          state.selectedTab == WatchlistFilterStatus.wantToWatch;
      return SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyStateView(
          icon: isWantToWatch
              ? Icons.bookmark_add_outlined
              : Icons.check_circle_outline_rounded,
          title: isWantToWatch
              ? 'Nothing to watch yet'
              : 'No watched movies yet',
          message: isWantToWatch
              ? 'Save movies from Discover to build your personal watchlist.'
              : 'Mark movies as watched once you finish watching them.',
          actionLabel: isWantToWatch && onExploreMovies != null
              ? 'Explore Discover'
              : null,
          onAction: isWantToWatch ? onExploreMovies : null,
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final isTablet =
              constraints.crossAxisExtent >= AppConstants.tabletBreakpoint;
          if (isTablet) {
            return SliverGrid.builder(
              itemCount: activeMovies.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 142,
              ),
              itemBuilder: (context, index) {
                final movie = activeMovies[index];
                final heroTag = 'watchlist-${movie.mediaKey}';
                return WatchlistMovieTile(
                  movie: movie,
                  heroTag: heroTag,
                  isMutating: state.isMutating(movie.mediaKey),
                  onTap: () => openDetails(context, movie, heroTag),
                  onToggleStatus: () => _handleToggleStatus(bodyContext, movie),
                  onRateAndNote: () => _openReviewDialog(context, movie),
                  onToggleUpNext: () =>
                      context.read<WatchlistCubit>().toggleUpNext(movie),
                  onLogRewatch: () =>
                      context.read<WatchlistCubit>().logRewatch(movie),
                  onManageCollections: () =>
                      CollectionPickerSheet.show(context, movie: movie),
                  onRemove: () => _confirmRemove(context, movie),
                );
              },
            );
          }

          return SliverList.separated(
            itemCount: activeMovies.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final movie = activeMovies[index];
              final heroTag = 'watchlist-${movie.mediaKey}';
              return WatchlistMovieTile(
                movie: movie,
                heroTag: heroTag,
                isMutating: state.isMutating(movie.mediaKey),
                onTap: () => openDetails(context, movie, heroTag),
                onToggleStatus: () => _handleToggleStatus(bodyContext, movie),
                onRateAndNote: () => _openReviewDialog(context, movie),
                onToggleUpNext: () =>
                    context.read<WatchlistCubit>().toggleUpNext(movie),
                onLogRewatch: () =>
                    context.read<WatchlistCubit>().logRewatch(movie),
                onManageCollections: () =>
                    CollectionPickerSheet.show(context, movie: movie),
                onRemove: () => _confirmRemove(context, movie),
              );
            },
          );
        },
      ),
    );
  }
}
