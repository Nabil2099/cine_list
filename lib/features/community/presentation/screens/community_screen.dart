import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/routing/movie_details_route.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auth_gate.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/profile_drawer_button.dart';
import '../../../../shared/models/movie_summary.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../watchlist/data/models/watchlist_movie_model.dart';
import '../../../watchlist/presentation/cubit/watchlist_cubit.dart';
import '../../data/models/movie_review_model.dart';
import '../bloc/community_bloc.dart';
import '../widgets/community_search_bar.dart';
import '../widgets/community_subview.dart';
import '../widgets/community_subview_switcher.dart';
import '../widgets/curated_lists_sliver.dart';
import '../widgets/featured_reviews_strip.dart';
import '../widgets/feed_review_card.dart';
import '../widgets/leaderboard_sliver.dart';
import '../widgets/polls_header_button.dart';
import '../widgets/weekly_challenge_banner.dart';

/// Community tab displaying Reviews, Curated Lists, and Leaderboard subviews.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  CommunitySubview _subview = CommunitySubview.reviews;

  void _openMovie(BuildContext context, MovieReviewModel review) {
    MovieDetailsRoute.push(
      context,
      movieId: review.movieId,
      initialMovie: MovieSummary(
        id: review.movieId,
        title: review.movieTitle,
        posterPath: review.posterPath,
        mediaType: review.mediaType,
      ),
      mediaType: review.mediaType,
    );
  }

  String _sectionTitle(CommunityState state) {
    if (state.searchQuery.trim().isNotEmpty) return 'Matching Reviews';
    if (state.followingOnly) return 'Following Reviews';
    return switch (state.sortOption) {
      CommunitySortOption.curated => 'Curated Reviews',
      CommunitySortOption.mostHelpful => 'Most Helpful Reviews',
      CommunitySortOption.highestRated => 'Highest Rated Reviews',
      CommunitySortOption.latest => 'Recent Reviews',
    };
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = context.select<AuthCubit, String?>(
      (c) => c.state.user?.uid,
    );
    final watchlistMovies = context
        .select<WatchlistCubit, List<WatchlistMovieModel>>(
          (w) => w.state.movies,
        );
    final savedMovieIds = {for (final m in watchlistMovies) m.mediaKey};
    final isWideWeb =
        kIsWeb &&
        MediaQuery.sizeOf(context).width >= AppConstants.tabletBreakpoint;

    return ColoredBox(
      color: AppColors.black,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: BlocConsumer<CommunityBloc, CommunityState>(
              listenWhen: (prev, curr) =>
                  (prev.feedbackMessage != curr.feedbackMessage &&
                      curr.feedbackMessage != null) ||
                  (prev.errorMessage != curr.errorMessage &&
                      curr.errorMessage != null &&
                      curr.status == CommunityStatus.loaded),
              listener: (context, state) {
                final msg = state.feedbackMessage ?? state.errorMessage;
                if (msg != null) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(msg)));
                  context.read<CommunityBloc>().add(
                    const CommunityFeedbackCleared(),
                  );
                }
              },
              builder: (context, state) {
                final bloc = context.read<CommunityBloc>();
                final reviews = state.filteredReviews;
                final showSpotlightSections =
                    _subview == CommunitySubview.reviews &&
                    !state.requiresSignInToRead &&
                    state.searchQuery.trim().isEmpty &&
                    !state.followingOnly;
                final featured =
                    showSpotlightSections && state.reviews.length >= 3
                    ? state.featuredReviews
                    : const <MovieReviewModel>[];
                final hiddenRawCount = state.hiddenRawReviewsCount;

                return RefreshIndicator(
                  color: AppColors.pacificBlue,
                  backgroundColor: AppColors.surfaceElevated,
                  onRefresh: () async {
                    bloc.add(const CommunityRefreshed());
                    await Future<void>.delayed(
                      const Duration(milliseconds: 450),
                    );
                  },
                  child: CustomScrollView(
                    scrollCacheExtent: const ScrollCacheExtent.pixels(600),
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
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
                                          'Community',
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Curated reviews, polls & cinema lists',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  PollsHeaderButton(
                                    pinnedPoll: state.pinnedPoll,
                                    currentUid: currentUid,
                                    onTap: () => context.push('/polls'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              CommunitySubviewSwitcher(
                                selected: _subview,
                                listsCount: state.curatedLists.length,
                                leaderboardCount: state.leaderboard.length,
                                onSelect: (subview) =>
                                    setState(() => _subview = subview),
                              ),
                              if (_subview == CommunitySubview.reviews &&
                                  !state.requiresSignInToRead) ...[
                                if (featured.isNotEmpty) ...[
                                  const SizedBox(height: 16),
                                  FeaturedReviewsStrip(
                                    reviews: featured,
                                    state: state,
                                    onTapReview: (r) => _openMovie(context, r),
                                  ),
                                ],
                                if (state.activeChallenge != null) ...[
                                  const SizedBox(height: 14),
                                  WeeklyChallengeBanner(
                                    challenge: state.activeChallenge!,
                                    isCompleted: state.activeChallenge!
                                        .isCompletedBy(currentUid),
                                    onOpenMovie: () {
                                      final c = state.activeChallenge!;
                                      MovieDetailsRoute.push(
                                        context,
                                        movieId: c.movieId,
                                        initialMovie: c.toMovieSummary(),
                                      );
                                    },
                                    onComplete: () async {
                                      final allowed =
                                          await AuthGate.requireAuth(
                                            context,
                                            actionLabel: 'join the Watch Party',
                                          );
                                      if (!allowed || !context.mounted) return;
                                      bloc.add(
                                        CommunityChallengeCompleted(
                                          state.activeChallenge!.id,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                                const SizedBox(height: 14),
                                CommunitySearchBar(
                                  query: state.searchQuery,
                                  onChanged: (q) =>
                                      bloc.add(CommunitySearchQueryChanged(q)),
                                ),
                                const SizedBox(height: 10),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      for (final option
                                          in CommunitySortOption.values) ...[
                                        ChoiceChip(
                                          label: Text(option.label),
                                          selected: state.sortOption == option,
                                          onSelected: (_) => bloc.add(
                                            CommunitySortChanged(option),
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                          ),
                                          selectedColor: AppColors.pacificBlue
                                              .withValues(alpha: 0.22),
                                          backgroundColor:
                                              AppColors.surfaceCard,
                                          side: BorderSide(
                                            color: state.sortOption == option
                                                ? AppColors.pacificBlue
                                                : AppColors.surfaceBorder,
                                          ),
                                          labelStyle: TextStyle(
                                            color: state.sortOption == option
                                                ? AppColors.pacificBlue
                                                : AppColors.textSecondary,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          showCheckmark: false,
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _sectionTitle(state),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge,
                                    ),
                                    if (hiddenRawCount > 0)
                                      TextButton(
                                        onPressed: () => bloc.add(
                                          const CommunitySortChanged(
                                            CommunitySortOption.latest,
                                          ),
                                        ),
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: Text(
                                          'Show all (${state.reviews.length})',
                                          style: const TextStyle(
                                            color: AppColors.pacificBlue,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      )
                                    else
                                      Text(
                                        '${reviews.length} ${reviews.length == 1 ? 'review' : 'reviews'}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                              ] else ...[
                                const SizedBox(height: 14),
                              ],
                            ],
                          ),
                        ),
                      ),
                      if (state.requiresSignInToRead)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: GuestPromptView(
                            icon: Icons.groups_rounded,
                            title: 'Join the CineList Community',
                            message: 'Sign in to browse community movie reviews, curated lists, and top critics.',
                          ),
                        )
                      else if (_subview == CommunitySubview.leaderboard)
                        LeaderboardSliver(
                          state: state,
                          currentUid: currentUid,
                          onToggleFollow: (uid) async {
                            final allowed = await AuthGate.requireAuth(
                              context,
                              actionLabel: 'follow critics',
                            );
                            if (!allowed || !context.mounted) return;
                            bloc.add(CommunityFollowToggled(uid));
                          },
                        )
                      else if (_subview == CommunitySubview.lists)
                        CuratedListsSliver(
                          state: state,
                          currentUid: currentUid,
                          savedMovieIds: savedMovieIds,
                          onToggleLike: (list) async {
                            final allowed = await AuthGate.requireAuth(
                              context,
                              actionLabel: 'upvote curated lists',
                            );
                            if (!allowed || !context.mounted) return;
                            bloc.add(CommunityCuratedListLikeToggled(list));
                          },
                          onDelete: (listId) =>
                              bloc.add(CommunityCuratedListDeleted(listId)),
                          onSaveAll: (movies) async {
                            final allowed = await AuthGate.requireAuth(
                              context,
                              actionLabel: 'save movies to your Watchlist',
                            );
                            if (!allowed || !context.mounted) return;
                            final watchlist = context.read<WatchlistCubit>();
                            var added = 0;
                            for (final m in movies) {
                              if (!savedMovieIds.contains(m.mediaKey)) {
                                await watchlist.addToWatchlist(
                                  m.toMovieSummary(),
                                );
                                added++;
                              }
                            }
                            if (context.mounted) {
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      added > 0
                                          ? 'Added $added movies to your Watchlist!'
                                          : 'All movies are already in your Watchlist.',
                                    ),
                                  ),
                                );
                            }
                          },
                          onCloneList: (list) async {
                            final allowed = await AuthGate.requireAuth(
                              context,
                              actionLabel: 'clone this list to your Watchlist',
                            );
                            if (!allowed || !context.mounted) return;
                            final res = await context
                                .read<WatchlistCubit>()
                                .cloneCuratedList(
                                  title: list.title,
                                  movies: list.movies
                                      .map((m) => m.toMovieSummary())
                                      .toList(),
                                );
                            if (res != null && context.mounted) {
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      res.addedCount > 0
                                          ? 'Cloned "${res.collectionName}" (${res.addedCount} new movies added)!'
                                          : 'Cloned "${res.collectionName}" to your Watchlist collections!',
                                    ),
                                  ),
                                );
                            }
                          },
                          onOpenMovie: (movie) {
                            MovieDetailsRoute.push(
                              context,
                              movieId: movie.movieId,
                              initialMovie: movie.toMovieSummary(),
                            );
                          },
                        )
                      else if (state.status == CommunityStatus.loading &&
                          state.reviews.isEmpty)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: LoadingView(message: 'Loading community...'),
                        )
                      else if (state.status == CommunityStatus.error &&
                          state.reviews.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: ErrorView(
                            title: 'Community Unavailable',
                            onRetry: () => context.read<CommunityBloc>().add(
                              const CommunityRefreshed(),
                            ),
                            message:
                                state.errorMessage ??
                                'Could not load community reviews.',
                          ),
                        )
                      else if (state.reviews.isEmpty)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyStateView(
                            icon: Icons.rate_review_outlined,
                            title: 'No community reviews yet',
                            message: 'Open any movie and tap "Write a Review" to start the conversation.',
                          ),
                        )
                      else if (reviews.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyStateView(
                            icon: Icons.filter_list_off_rounded,
                            title: 'No matching reviews',
                            message: state.followingOnly
                                ? 'Follow critics or turn off the Following filter to see more reviews.'
                                : 'Try another movie title, reviewer name, or keyword.',
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                          sliver: SliverList.separated(
                            itemCount: reviews.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final review = reviews[index];
                              return FeedReviewCard(
                                key: ValueKey(review.id),
                                review: review,
                                state: state,
                                currentUid: currentUid,
                                isSaved: savedMovieIds.contains(
                                  review.mediaKey,
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
