import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/auth_gate.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/rating_badge.dart';
import '../../../../shared/models/movie_summary.dart';
import '../../../../shared/widgets/movie_poster.dart';
import '../../../watchlist/presentation/cubit/watchlist_cubit.dart';
import '../../../watchlist/presentation/cubit/watchlist_state.dart';
import '../../data/models/cast_member_model.dart';
import '../../data/models/movie_details_model.dart';
import '../../data/models/movie_video_model.dart';
import '../../data/models/watch_provider_model.dart';
import 'circle_icon_button.dart';
import 'loaded_body.dart';

class DetailsContent extends StatelessWidget {
  const DetailsContent({
    super.key,
    required this.details,
    required this.cast,
    required this.isLoadingDetails,
    this.trailer,
    this.similarMovies = const [],
    this.watchProviders = const [],
    this.fallbackSummary,
    this.heroTag,
  });

  final MovieDetailsModel? details;
  final List<CastMemberModel> cast;
  final MovieVideoModel? trailer;
  final List<MovieSummary> similarMovies;
  final List<WatchProviderModel> watchProviders;
  final bool isLoadingDetails;
  final MovieSummary? fallbackSummary;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth >= AppConstants.tabletBreakpoint;
    final backdropHeight = isWide ? 360.0 : 235.0;

    final movieId = details?.id ?? fallbackSummary?.id ?? 0;
    final key = details?.mediaKey ?? fallbackSummary?.mediaKey ?? 0;
    final title = details?.title ?? fallbackSummary?.title ?? 'Untitled';
    final posterPath = details?.posterPath ?? fallbackSummary?.posterPath;
    final backdropPath = details?.backdropPath ?? fallbackSummary?.backdropPath;
    final releaseDate = details?.releaseDate ?? fallbackSummary?.releaseDate;
    final voteAverage =
        details?.voteAverage ?? fallbackSummary?.voteAverage ?? 0.0;
    final summaryForBookmark = details?.toMovieSummary() ?? fallbackSummary!;

    final backdropUrl =
        ApiConstants.backdropUrl(backdropPath) ??
        ApiConstants.posterUrl(posterPath);

    final runtimeText = Formatters.runtime(details?.runtime);
    final yearText = Formatters.releaseYear(releaseDate);
    final tvParts = <String>[
      if (details?.numberOfSeasons != null && details!.numberOfSeasons! > 0)
        '${details!.numberOfSeasons} ${details!.numberOfSeasons == 1 ? 'Season' : 'Seasons'}',
      if (details?.numberOfEpisodes != null && details!.numberOfEpisodes! > 0)
        '${details!.numberOfEpisodes} eps',
    ];
    final metaLine = [
      yearText,
      if (details?.mediaType == MediaType.tv && tvParts.isNotEmpty)
        ...tvParts
      else if (runtimeText.isNotEmpty)
        runtimeText,
    ].join('  •  ');

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SizedBox(
            height: backdropHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (backdropUrl != null)
                  CachedNetworkImage(
                    imageUrl: backdropUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, _) =>
                        Container(color: AppColors.surfaceCard),
                    errorWidget: (_, _, _) =>
                        Container(color: AppColors.surfaceCard),
                  )
                else
                  Container(color: AppColors.surfaceCard),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.45, 1.0],
                      colors: [
                        AppColors.black.withValues(alpha: 0.55),
                        Colors.transparent,
                        AppColors.black,
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleIconButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          tooltip: 'Back',
                          onTap: () => context.canPop()
                              ? context.pop()
                              : context.go('/discover'),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleIconButton(
                              icon: Icons.share_outlined,
                              tooltip: 'Share movie',
                              onTap: () => SharePlus.instance.share(
                                ShareParams(
                                  text:
                                      'Check out "$title" ($yearText) on CineList — TMDB ${voteAverage.toStringAsFixed(1)}★\nhttps://www.themoviedb.org/${key < 0 ? 'tv' : 'movie'}/$movieId',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            BlocBuilder<WatchlistCubit, WatchlistState>(
                              builder: (context, watchlistState) {
                                final savedItem = watchlistState.findById(key);
                                final isSaved = savedItem != null;
                                final isMutating = watchlistState.isMutating(
                                  key,
                                );
                                final watchlistCubit = context
                                    .read<WatchlistCubit>();

                                return CircleIconButton(
                                  icon: isSaved
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  iconColor: isSaved
                                      ? AppColors.pacificBlue
                                      : AppColors.textPrimary,
                                  tooltip: isSaved
                                      ? 'Remove from Watchlist'
                                      : 'Add to Watchlist',
                                  onTap: isMutating
                                      ? null
                                      : () async {
                                          final allowed =
                                              await AuthGate.requireAuth(
                                                context,
                                                actionLabel: 'save movies to your Watchlist',
                                              );
                                          if (!allowed || !context.mounted) {
                                            return;
                                          }
                                          if (isSaved) {
                                            watchlistCubit.removeFromWatchlist(
                                              key,
                                              title: title,
                                            );
                                          } else {
                                            watchlistCubit.addToWatchlist(
                                              summaryForBookmark,
                                            );
                                          }
                                        },
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  isWide ? 20 : 16,
                  0,
                  isWide ? 20 : 16,
                  28,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        MoviePoster(
                          posterPath: posterPath,
                          width: isWide ? 132 : 88,
                          height: isWide ? 196 : 130,
                          borderRadius: isWide ? 16 : 13,
                          heroTag: heroTag,
                          highRes: true,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                metaLine,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 10),
                              RatingBadge(
                                rating: voteAverage,
                                fontSize: 14,
                                iconSize: 17,
                                filled: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: isLoadingDetails || details == null
                          ? const MovieDetailsSkeleton(
                              key: ValueKey('details-skeleton'),
                            )
                          : LoadedBody(
                              key: ValueKey('details-loaded-${details!.id}'),
                              details: details!,
                              cast: cast,
                              trailer: trailer,
                              similarMovies: similarMovies,
                              watchProviders: watchProviders,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
