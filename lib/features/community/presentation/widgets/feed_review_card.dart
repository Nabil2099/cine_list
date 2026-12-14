import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/routing/movie_details_route.dart';
import '../../../../core/widgets/auth_gate.dart';
import '../../../../shared/models/movie_summary.dart';
import '../../../watchlist/presentation/cubit/watchlist_cubit.dart';
import '../../data/models/movie_review_model.dart';
import '../../data/repositories/community_repository.dart';
import '../bloc/community_bloc.dart';
import 'community_review_card.dart';
import 'report_review_dialog.dart';
import 'review_replies_sheet.dart';
import 'user_profile_dialog.dart';

class FeedReviewCard extends StatelessWidget {
  const FeedReviewCard({
    super.key,
    required this.review,
    required this.state,
    required this.currentUid,
    required this.isSaved,
  });
  final MovieReviewModel review;
  final CommunityState state;
  final String? currentUid;
  final bool isSaved;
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

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CommunityBloc>();
    final authorProfile = state.userProfilesByUid[review.uid];
    final isAuthorAdmin = state.adminUids.contains(review.uid);
    final isAuthorMod = state.moderatorUids.contains(review.uid);

    return CommunityReviewCard(
      review: review,
      isOwner: review.uid == currentUid,
      isLiked: review.isLikedBy(currentUid),
      isDisliked: review.isDislikedBy(currentUid),
      authorPhotoBase64: authorProfile?.photoBase64,
      authorReputation: authorProfile?.reputation ?? 0,
      isAuthorAdmin: isAuthorAdmin,
      isAuthorModerator: isAuthorMod,
      isInWatchlist: isSaved,
      onMovieTap: () => _openMovie(context, review),
      onToggleWatchlist: () async {
        final allowed = await AuthGate.requireAuth(
          context,
          actionLabel: 'save movies to your Watchlist',
        );
        if (!allowed || !context.mounted) return;
        final watchlist = context.read<WatchlistCubit>();

        if (isSaved) {
          await watchlist.removeFromWatchlist(
            review.mediaKey,
            title: review.movieTitle,
          );
        } else {
          await watchlist.addToWatchlist(
            MovieSummary(
              id: review.movieId,
              mediaType: review.mediaType,
              title: review.movieTitle,
              posterPath: review.posterPath,
            ),
          );
        }
      },
      onAuthorTap: () => UserProfileDialog.show(
        context,
        uid: review.uid,
        fallbackName: review.authorName,
        fallbackAvatarKey: review.authorAvatarKey,
      ),
      onToggleLike: () async {
        final allowed = await AuthGate.requireAuth(
          context,
          actionLabel: 'react to reviews',
        );
        if (!allowed || !context.mounted) return;
        bloc.add(CommunityReactionToggled(review: review, isLike: true));
      },
      onToggleDislike: () async {
        final allowed = await AuthGate.requireAuth(
          context,
          actionLabel: 'react to reviews',
        );
        if (!allowed || !context.mounted) return;
        bloc.add(CommunityReactionToggled(review: review, isLike: false));
      },
      onReply: () => ReviewRepliesSheet.show(
        context,
        review: review,
        repository: sl<CommunityRepository>(),
      ),
      onReport: () async {
        final allowed = await AuthGate.requireAuth(
          context,
          actionLabel: 'report a review',
        );
        if (!allowed || !context.mounted) return;
        final res = await ReportReviewDialog.show(
          context,
          authorName: review.authorName,
        );
        if (res != null && context.mounted) {
          bloc.add(
            CommunityReviewReported(
              review: review,
              reason: res.reason,
              details: res.details,
            ),
          );
        }
      },
      onShare: () => SharePlus.instance.share(
        ShareParams(
          text:
              '${review.authorName} rated "${review.movieTitle}" ${review.rating}/5 on CineList:\n\n"${review.comment}"\n\nhttps://www.themoviedb.org/${review.mediaType.name}/${review.movieId}',
        ),
      ),
      onDelete: () => bloc.add(CommunityReviewDeleted(review.id)),
    );
  }
}
