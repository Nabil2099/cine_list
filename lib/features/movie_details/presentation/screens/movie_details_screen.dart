import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../shared/models/movie_summary.dart';
import '../cubit/movie_details_cubit.dart';
import '../widgets/movie_details_view.dart';

/// Movie/Series Details screen pushed onto Navigator from Discover or Watchlist.
class MovieDetailsScreen extends StatelessWidget {
  const MovieDetailsScreen({
    super.key,
    required this.movieId,
    this.initialMovie,
    this.heroTag,
    this.mediaType,
  });

  final int movieId;
  final MovieSummary? initialMovie;
  final String? heroTag;
  final MediaType? mediaType;

  @override
  Widget build(BuildContext context) {
    final effectiveType =
        mediaType ?? initialMovie?.mediaType ?? MediaType.movie;
    return BlocProvider<MovieDetailsCubit>(
      create: (_) =>
          sl<MovieDetailsCubit>()..loadMovie(movieId, mediaType: effectiveType),
      child: MovieDetailsView(
        movieId: movieId,
        initialMovie: initialMovie,
        heroTag: heroTag,
        mediaType: effectiveType,
      ),
    );
  }
}
