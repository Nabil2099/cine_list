import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auth_gate.dart';
import '../../../../core/widgets/profile_drawer_button.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../cubit/watchlist_cubit.dart';
import '../cubit/watchlist_state.dart';
import '../widgets/collections_bar.dart';
import '../widgets/tonights_pick_dialog.dart';
import '../widgets/watchlist_body_sliver.dart';
import '../widgets/watchlist_stats_card.dart';
import '../widgets/watchlist_tabs.dart';

/// My Watchlist screen displaying stats, search/sort, Want to Watch, and Watched.
class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key, this.onExploreMovies});

  final VoidCallback? onExploreMovies;

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSignedIn = context.select<AuthCubit, bool>(
      (c) => c.state.status == AuthStatus.authenticated,
    );
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final isWideWeb = kIsWeb && viewportWidth >= AppConstants.tabletBreakpoint;

    if (!isSignedIn) {
      return ColoredBox(
        color: AppColors.black,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Row(
                      children: [
                        if (!isWideWeb) ...[
                          const ProfileDrawerButton(),
                          const SizedBox(width: 12),
                        ],
                        Text(
                          'My Watchlist',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: GuestPromptView(
                      icon: Icons.bookmark_border_rounded,
                      title: 'Your Personal Watchlist',
                      message: 'Sign in to save Want to Watch titles, mark films watched, track your stats, and curate custom movie lists.',
                      secondaryLabel: widget.onExploreMovies != null
                          ? 'Explore Discover'
                          : null,
                      onSecondaryTap: widget.onExploreMovies,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return ColoredBox(
      color: AppColors.black,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: BlocConsumer<WatchlistCubit, WatchlistState>(
              listenWhen: (prev, curr) =>
                  (prev.feedbackMessage != curr.feedbackMessage &&
                      curr.feedbackMessage != null) ||
                  (prev.errorMessage != curr.errorMessage &&
                      curr.errorMessage != null &&
                      curr.status == WatchlistLoadStatus.loaded),
              listener: (context, state) {
                final message = state.feedbackMessage ?? state.errorMessage;
                if (message != null) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(message)));
                  context.read<WatchlistCubit>().clearFeedback();
                }
              },
              builder: (context, state) {
                final totalSaved = state.movies.length;
                final activeMovies = state.activeTabMovies;
                final canPickTonight =
                    state.wantToWatchMovies.isNotEmpty ||
                    activeMovies.isNotEmpty;

                return CustomScrollView(
                  scrollCacheExtent: const ScrollCacheExtent.pixels(600),
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (!isWideWeb) ...[
                                  const ProfileDrawerButton(),
                                  const SizedBox(width: 12),
                                ],
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'My Watchlist',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$totalSaved ${totalSaved == 1 ? 'movie' : 'movies'} saved',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                if (canPickTonight) ...[
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      final candidates =
                                          state.wantToWatchMovies.isNotEmpty
                                          ? state.wantToWatchMovies
                                          : activeMovies;
                                      TonightsPickDialog.show(
                                        context,
                                        allCandidates: candidates,
                                        collectionCandidates:
                                            state.selectedCollection != null
                                            ? activeMovies
                                            : null,
                                        collectionName:
                                            state.selectedCollection?.name,
                                        onOpenDetails: (picked) =>
                                            WatchlistBodySliver.openDetails(
                                              context,
                                              picked,
                                              'pick-${picked.movieId}',
                                            ),
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.pacificBlue,
                                      backgroundColor: AppColors.pacificBlue
                                          .withValues(alpha: 0.12),
                                      side: BorderSide(
                                        color: AppColors.pacificBlue.withValues(
                                          alpha: 0.45,
                                        ),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.casino_rounded,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      'Pick',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                PopupMenuButton<WatchlistSortOption>(
                                  tooltip: 'Sort watchlist',
                                  color: AppColors.surfaceElevated,
                                  initialValue: state.sortOption,
                                  onSelected: (opt) => context
                                      .read<WatchlistCubit>()
                                      .setSortOption(opt),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceCard,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.surfaceBorder,
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.sort_rounded,
                                          size: 17,
                                          color: AppColors.khakiBeige,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'Sort',
                                          style: TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  itemBuilder: (_) => WatchlistSortOption.values
                                      .map(
                                        (opt) =>
                                            PopupMenuItem<WatchlistSortOption>(
                                              value: opt,
                                              child: Row(
                                                children: [
                                                  if (opt == state.sortOption)
                                                    const Icon(
                                                      Icons.check_rounded,
                                                      size: 17,
                                                      color:
                                                          AppColors.pacificBlue,
                                                    )
                                                  else
                                                    const SizedBox(width: 17),
                                                  const SizedBox(width: 8),
                                                  Text(opt.label),
                                                ],
                                              ),
                                            ),
                                      )
                                      .toList(),
                                ),
                              ],
                            ),
                            if (totalSaved > 0) ...[
                              const SizedBox(height: 12),
                              WatchlistStatsCard(
                                totalMovies: totalSaved,
                                watchedCount: state.watchedMovies.length,
                                completionPercent: state.completionPercent,
                                totalMinutesWatched: state.totalMinutesWatched,
                                averagePersonalRating:
                                    state.averagePersonalRating,
                                onTap: () => context.push('/stats'),
                              ),
                            ],
                            const SizedBox(height: 12),
                            WatchlistTabs(
                              selectedTab: state.selectedTab,
                              wantToWatchCount: state.wantToWatchMovies.length,
                              watchedCount: state.watchedMovies.length,
                              onTabSelected: (tab) =>
                                  context.read<WatchlistCubit>().selectTab(tab),
                            ),
                            if (totalSaved > 0 ||
                                state.collections.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              CollectionsBar(state: state),
                            ],
                            if (totalSaved > 2) ...[
                              const SizedBox(height: 10),
                              TextField(
                                controller: _searchController,
                                onChanged: (q) => context
                                    .read<WatchlistCubit>()
                                    .setSearchQuery(q),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13.5,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Filter your watchlist...',
                                  prefixIcon: const Icon(
                                    Icons.search_rounded,
                                    size: 19,
                                  ),
                                  suffixIcon: state.searchQuery.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(
                                            Icons.close_rounded,
                                            size: 18,
                                          ),
                                          onPressed: () {
                                            _searchController.clear();
                                            context
                                                .read<WatchlistCubit>()
                                                .setSearchQuery('');
                                          },
                                        )
                                      : null,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    WatchlistBodySliver(
                      state: state,
                      activeMovies: activeMovies,
                      onExploreMovies: widget.onExploreMovies,
                      searchController: _searchController,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
