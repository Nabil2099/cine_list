import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/movie_poster.dart';
import '../../data/models/movie_review_model.dart';
import '../bloc/community_bloc.dart';
import 'reply_count_label.dart';
import 'user_avatar_widget.dart';

class FeaturedReviewsStrip extends StatelessWidget {
  const FeaturedReviewsStrip({
    super.key,
    required this.reviews,
    required this.state,
    required this.onTapReview,
  });

  final List<MovieReviewModel> reviews;
  final CommunityState state;
  final ValueChanged<MovieReviewModel> onTapReview;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Featured Reviews',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.khakiBeige,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 138,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: reviews.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final review = reviews[index];
              final authorProfile = state.userProfilesByUid[review.uid];
              final isAdmin = state.adminUids.contains(review.uid);
              final isMod = state.moderatorUids.contains(review.uid);

              return RepaintBoundary(
                child: InkWell(
                  onTap: () => onTapReview(review),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 280,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.surfaceCard,
                          AppColors.pacificBlue.withValues(alpha: 0.08),
                        ],
                      ),
                      border: Border.all(
                        color: AppColors.pacificBlue.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MoviePoster(
                          posterPath: review.posterPath,
                          width: 60,
                          height: 92,
                          borderRadius: 10,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                review.movieTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.khakiBeige,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  UserAvatar(
                                    avatarKey: review.authorAvatarKey,
                                    photoBase64: authorProfile?.photoBase64,
                                    reputation: authorProfile?.reputation ?? 0,
                                    isAdmin: isAdmin,
                                    isModerator: isMod,
                                    showRankBadge: false,
                                    radius: 9,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      review.authorName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 13,
                                    color: AppColors.starAmber,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${review.rating}',
                                    style: const TextStyle(
                                      color: AppColors.starAmber,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Expanded(
                                child: Text(
                                  review.hasSpoilers
                                      ? 'Contains spoilers · Tap to read'
                                      : review.comment,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: review.hasSpoilers
                                        ? AppColors.khakiBeige
                                        : AppColors.textPrimary,
                                    fontSize: 12,
                                    height: 1.32,
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.thumb_up_outlined,
                                    size: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${review.likedBy.length}',
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  ReplyCountLabel(
                                    reviewId: review.id,
                                    compact: true,
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
