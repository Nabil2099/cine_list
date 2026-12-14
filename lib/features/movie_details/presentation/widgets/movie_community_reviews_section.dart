import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auth_gate.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../community/data/models/movie_review_model.dart';
import '../../../community/presentation/bloc/community_bloc.dart';
import '../../../community/presentation/widgets/community_review_card.dart';
import '../../../community/presentation/widgets/report_review_dialog.dart';
import '../../../community/presentation/widgets/user_profile_dialog.dart';
import '../../data/models/movie_details_model.dart';
import 'community_consensus_card.dart';
import '../../../community/presentation/open_rate_review.dart';
import 'review_sort_pill.dart';

class MovieCommunityReviewsSection extends StatefulWidget {
  const MovieCommunityReviewsSection({super.key, required this.details});

  final MovieDetailsModel details;

  @override
  State<MovieCommunityReviewsSection> createState() =>
      _MovieCommunityReviewsSectionState();
}

class _MovieCommunityReviewsSectionState
    extends State<MovieCommunityReviewsSection> {
  bool _sortByCurated = true;

  @override
  Widget build(BuildContext context) {
    final details = widget.details;
    final currentUid = context.select<AuthCubit, String?>(
      (c) => c.state.user?.uid,
    );
    final movieReviews = context.select<CommunityBloc, List<MovieReviewModel>>(
      (b) => b.state.reviewsForMovie(
        details.mediaKey,
        sortByCurated: _sortByCurated,
      ),
    );
    final communityState = context.watch<CommunityBloc>().state;
    MovieReviewModel? myReview;
    for (final r in movieReviews) {
      if (r.uid == currentUid) {
        myReview = r;
        break;
      }
    }
    final avgCommunityRating = movieReviews.isEmpty
        ? null
        : movieReviews.fold<int>(0, (sum, r) => sum + r.rating) /
              movieReviews.length;

    return BlocListener<CommunityBloc, CommunityState>(
      listenWhen: (prev, curr) =>
          (prev.feedbackMessage != curr.feedbackMessage &&
              curr.feedbackMessage != null) ||
          (prev.errorMessage != curr.errorMessage && curr.errorMessage != null),
      listener: (context, state) {
        final msg = state.feedbackMessage ?? state.errorMessage;
        if (msg != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(msg)));
          context.read<CommunityBloc>().add(const CommunityFeedbackCleared());
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Community Reviews (${movieReviews.length})',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (avgCommunityRating != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.starAmber.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.starAmber.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          '★ ${avgCommunityRating.toStringAsFixed(1)}',
                          style: const TextStyle(
                            color: AppColors.starAmber,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () => openUnifiedRateReview(
                  context,
                  movie: details.toMovieSummary(),
                  runtimeMinutes: details.runtime,
                  defaultPublishToCommunity: true,
                ),
                icon: Icon(
                  myReview != null
                      ? Icons.edit_outlined
                      : Icons.rate_review_outlined,
                  size: 17,
                  color: AppColors.pacificBlue,
                ),
                label: Text(
                  myReview != null ? 'Edit Review' : 'Write Review',
                  style: const TextStyle(
                    color: AppColors.pacificBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (movieReviews.length > 1) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                ReviewSortPill(
                  label: 'Top Reviews',
                  selected: _sortByCurated,
                  onTap: () => setState(() => _sortByCurated = true),
                ),
                const SizedBox(width: 8),
                ReviewSortPill(
                  label: 'Recent',
                  selected: !_sortByCurated,
                  onTap: () => setState(() => _sortByCurated = false),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          if (movieReviews.length >= 3) ...[
            CommunityConsensusCard(
              movieTitle: details.title,
              reviews: movieReviews,
            ),
            const SizedBox(height: 10),
          ],
          if (communityState.requiresSignInToRead && movieReviews.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Sign in to read community reviews for this film.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: () => AuthGate.openAuth(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.pacificBlue,
                      foregroundColor: AppColors.black,
                    ),
                    child: const Text('Sign In'),
                  ),
                ],
              ),
            )
          else if (movieReviews.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: const Text(
                'No community reviews yet. Be the first to share your thoughts!',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13.5,
                ),
              ),
            )
          else
            Column(
              children: movieReviews.map((review) {
                final authorProfile =
                    communityState.userProfilesByUid[review.uid];
                final isAuthorAdmin = communityState.adminUids.contains(
                  review.uid,
                );
                final isAuthorMod = communityState.moderatorUids.contains(
                  review.uid,
                );
                final bloc = context.read<CommunityBloc>();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CommunityReviewCard(
                    review: review,
                    isOwner: review.uid == currentUid,
                    isLiked: review.isLikedBy(currentUid),
                    isDisliked: review.isDislikedBy(currentUid),
                    authorPhotoBase64: authorProfile?.photoBase64,
                    authorReputation: authorProfile?.reputation ?? 0,
                    isAuthorAdmin: isAuthorAdmin,
                    isAuthorModerator: isAuthorMod,
                    showMovieHeader: false,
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
                      bloc.add(
                        CommunityReactionToggled(review: review, isLike: true),
                      );
                    },
                    onToggleDislike: () async {
                      final allowed = await AuthGate.requireAuth(
                        context,
                        actionLabel: 'react to reviews',
                      );
                      if (!allowed || !context.mounted) return;
                      bloc.add(
                        CommunityReactionToggled(review: review, isLike: false),
                      );
                    },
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
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
