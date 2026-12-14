import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/genre_chip.dart';
import '../../../../shared/models/movie_summary.dart';
import '../../../watchlist/data/models/watchlist_movie_model.dart';
import '../../../watchlist/presentation/cubit/watchlist_cubit.dart';
import '../../data/models/cast_member_model.dart';
import '../../data/models/movie_details_model.dart';
import '../../data/models/movie_video_model.dart';
import '../../data/models/watch_provider_model.dart';
import 'cast_filmography_sheet.dart';
import 'cast_section.dart';
import 'movie_community_reviews_section.dart';
import '../../../community/presentation/open_rate_review.dart';
import 'personal_review_card.dart';
import 'similar_movies_section.dart';
import 'trailer_section.dart';
import 'watch_providers_section.dart';

class LoadedBody extends StatelessWidget {
  const LoadedBody({
    super.key,
    required this.details,
    required this.cast,
    this.trailer,
    this.similarMovies = const [],
    this.watchProviders = const [],
  });

  final MovieDetailsModel details;
  final List<CastMemberModel> cast;
  final MovieVideoModel? trailer;
  final List<MovieSummary> similarMovies;
  final List<WatchProviderModel> watchProviders;

  @override
  Widget build(BuildContext context) {
    final savedItem = context.select<WatchlistCubit, WatchlistMovieModel?>(
      (c) => c.state.findById(details.mediaKey),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (details.genres.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: details.genres.map((g) => GenreChip(label: g)).toList(),
          ),
          const SizedBox(height: 24),
        ],
        if (savedItem != null && savedItem.isWatched) ...[
          PersonalReviewCard(
            savedItem: savedItem,
            onEdit: () => openUnifiedRateReview(
              context,
              movie: details.toMovieSummary(),
              runtimeMinutes: details.runtime,
              defaultPublishToCommunity: false,
            ),
          ),
          const SizedBox(height: 22),
        ],
        Text('Overview', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        Text(
          details.overview.trim().isNotEmpty
              ? details.overview
              : 'No overview available for this title.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        if (watchProviders.isNotEmpty) ...[
          const SizedBox(height: 26),
          WatchProvidersSection(providers: watchProviders),
        ],
        if (trailer != null) ...[
          const SizedBox(height: 26),
          TrailerSection(trailer: trailer!),
        ],
        if (cast.isNotEmpty) ...[
          const SizedBox(height: 26),
          CastSection(
            cast: cast,
            onCastTap: (member) =>
                CastFilmographySheet.show(context, castMember: member),
          ),
        ],
        if (similarMovies.isNotEmpty) ...[
          const SizedBox(height: 26),
          SimilarMoviesSection(movies: similarMovies),
        ],
        const SizedBox(height: 26),
        MovieCommunityReviewsSection(details: details),
      ],
    );
  }
}
