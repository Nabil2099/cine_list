import 'package:equatable/equatable.dart';

import '../../../../shared/models/movie_summary.dart';

/// Aggregated CineList community rating snapshot for a single movie.
class CommunityMovieSpotlight extends Equatable {
  const CommunityMovieSpotlight({
    required this.movieId,
    this.mediaType = MediaType.movie,
    required this.movieTitle,
    this.posterPath,
    required this.averageRating,
    required this.reviewCount,
    required this.totalLikes,
    required this.latestReviewedAt,
  });

  final int movieId;
  final MediaType mediaType;
  final String movieTitle;
  final String? posterPath;
  final double averageRating;
  final int reviewCount;
  final int totalLikes;
  final DateTime latestReviewedAt;

  @override
  List<Object?> get props => [
    movieId,
    mediaType,
    movieTitle,
    posterPath,
    averageRating,
    reviewCount,
    totalLikes,
    latestReviewedAt,
  ];
}
