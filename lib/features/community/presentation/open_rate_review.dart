import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/auth_gate.dart';
import '../../../shared/models/movie_summary.dart';
import '../../auth/presentation/cubit/auth_cubit.dart';
import 'bloc/community_bloc.dart';
import 'screens/rate_review_screen.dart';
import '../../watchlist/presentation/cubit/watchlist_cubit.dart';

Future<void> openUnifiedRateReview(
  BuildContext context, {
  required MovieSummary movie,
  int? runtimeMinutes,
  required bool defaultPublishToCommunity,
}) async {
  final allowed = await AuthGate.requireAuth(
    context,
    actionLabel: 'rate and review movies',
  );
  if (!allowed || !context.mounted) return;

  final watchlist = context.read<WatchlistCubit>();
  final auth = context.read<AuthCubit>();
  final community = context.read<CommunityBloc>();
  final currentUid = auth.state.user?.uid;
  if (currentUid == null) return;
  final savedItem = watchlist.state.findById(movie.mediaKey);
  final myReview = community.state
      .reviewsForMovie(movie.mediaKey)
      .where((review) => review.uid == currentUid)
      .firstOrNull;
  final result = await RateReviewScreen.open(
    context,
    movie: movie,
    saveDraft: (draft) async {
      if (auth.state.user?.uid != currentUid || watchlist.isClosed) {
        return false;
      }
      return watchlist.logWatchedMovie(
        movie,
        runtimeMinutes: runtimeMinutes,
        userRating: draft.rating,
        userNote: draft.reviewText,
        updateReviewFields: true,
      );
    },
    initialRating: savedItem?.userRating ?? myReview?.rating,
    initialText: myReview?.comment ?? savedItem?.userNote,
    initialPublishToCommunity: myReview != null || defaultPublishToCommunity,
    initialHasSpoilers: myReview?.hasSpoilers ?? false,
    isEditingExistingCommunityReview: myReview != null,
  );

  if (result == null ||
      auth.state.user?.uid != currentUid ||
      community.isClosed ||
      community.currentUid != currentUid) {
    return;
  }

  if (result.publishToCommunity &&
      result.rating != null &&
      result.reviewText.trim().length >= 5) {
    community.add(
      CommunityReviewSubmitted(
        movie: movie,
        rating: result.rating!,
        comment: result.reviewText.trim(),
        hasSpoilers: result.hasSpoilers,
      ),
    );
  }
}
