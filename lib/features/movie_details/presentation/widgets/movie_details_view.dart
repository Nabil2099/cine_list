import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auth_gate.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../shared/models/movie_summary.dart';
import '../../../watchlist/presentation/cubit/watchlist_cubit.dart';
import '../../../watchlist/presentation/cubit/watchlist_state.dart';
import '../cubit/movie_details_cubit.dart';
import '../cubit/movie_details_state.dart';
import 'details_action_bar.dart';
import 'details_content.dart';
import '../../../community/presentation/open_rate_review.dart';

class MovieDetailsView extends StatelessWidget {
  const MovieDetailsView({
    super.key,
    required this.movieId,
    this.initialMovie,
    this.heroTag,
    required this.mediaType,
  });

  final int movieId;
  final MovieSummary? initialMovie;
  final String? heroTag;
  final MediaType mediaType;

  @override
  Widget build(BuildContext context) {
    return BlocListener<WatchlistCubit, WatchlistState>(
      listenWhen: (prev, curr) =>
          (prev.feedbackMessage != curr.feedbackMessage &&
              curr.feedbackMessage != null) ||
          (prev.errorMessage != curr.errorMessage && curr.errorMessage != null),
      listener: (context, state) {
        final msg = state.feedbackMessage ?? state.errorMessage;
        if (msg != null) {
          final isAddFeedback =
              state.feedbackMessage != null && !msg.startsWith('Removed');
          final router = GoRouter.of(context);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(msg),
                action: isAddFeedback
                    ? SnackBarAction(
                        label: 'Watchlist',
                        textColor: AppColors.pacificBlue,
                        onPressed: () => router.go('/watchlist'),
                      )
                    : null,
              ),
            );
          context.read<WatchlistCubit>().clearFeedback();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.black,
        body: BlocBuilder<MovieDetailsCubit, MovieDetailsState>(
          builder: (context, detailsState) {
            final isLoading =
                detailsState.status == MovieDetailsStatus.loading ||
                detailsState.status == MovieDetailsStatus.initial;

            if (isLoading && initialMovie == null) {
              return const LoadingView(message: 'Loading movie details...');
            }

            if (detailsState.status == MovieDetailsStatus.error) {
              return SafeArea(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ErrorView(
                        title: 'Could Not Load Details',
                        message:
                            detailsState.errorMessage ??
                            'Unable to load movie information.',
                        onRetry: () => context
                            .read<MovieDetailsCubit>()
                            .loadMovie(movieId, mediaType: mediaType),
                      ),
                    ),
                  ],
                ),
              );
            }

            return DetailsContent(
              details: detailsState.details,
              cast: detailsState.cast,
              trailer: detailsState.trailer,
              similarMovies: detailsState.similarMovies,
              watchProviders: detailsState.watchProviders,
              fallbackSummary: initialMovie,
              isLoadingDetails: isLoading,
              heroTag: heroTag,
            );
          },
        ),
        bottomNavigationBar: BlocBuilder<MovieDetailsCubit, MovieDetailsState>(
          builder: (context, detailsState) {
            final summary =
                detailsState.details?.toMovieSummary() ?? initialMovie;
            if (summary == null) return const SizedBox.shrink();

            return BlocBuilder<WatchlistCubit, WatchlistState>(
              builder: (context, watchlistState) {
                final savedItem = watchlistState.findById(summary.mediaKey);
                final isMutating = watchlistState.isMutating(summary.mediaKey);
                final watchlistCubit = context.read<WatchlistCubit>();

                return DetailsActionBar(
                  savedItem: savedItem,
                  isMutating: isMutating,
                  onAddToWatchlist: () async {
                    final allowed = await AuthGate.requireAuth(
                      context,
                      actionLabel: 'save movies to your Watchlist',
                    );
                    if (!allowed || !context.mounted) return;
                    watchlistCubit.addToWatchlist(summary);
                  },
                  onMarkWatched: () async {
                    final allowed = await AuthGate.requireAuth(
                      context,
                      actionLabel: 'log watched movies',
                    );
                    if (!allowed || !context.mounted) return;
                    final saved = await watchlistCubit.logWatchedMovie(
                      summary,
                      runtimeMinutes: detailsState.details?.runtime,
                    );
                    if (saved && context.mounted) {
                      await openUnifiedRateReview(
                        context,
                        movie: summary,
                        runtimeMinutes: detailsState.details?.runtime,
                        defaultPublishToCommunity: false,
                      );
                    }
                  },
                  onRateAndReview: () => openUnifiedRateReview(
                    context,
                    movie: summary,
                    runtimeMinutes: detailsState.details?.runtime,
                    defaultPublishToCommunity: false,
                  ),
                  onUnwatch: () {
                    if (savedItem != null) {
                      watchlistCubit.toggleWatchedStatus(savedItem);
                    }
                  },
                  onRemove: () => watchlistCubit.removeFromWatchlist(
                    summary.mediaKey,
                    title: summary.title,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
