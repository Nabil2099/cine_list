import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/retryable_stream_builder.dart';
import '../../../community/data/models/movie_review_model.dart';
import '../../../community/data/repositories/community_repository.dart';
import '../../../community/presentation/widgets/user_avatar_widget.dart';

class AllReviewsTab extends StatelessWidget {
  const AllReviewsTab({
    super.key,
    required this.repo,
    required this.onDeleteReview,
  });

  final CommunityRepository repo;
  final Future<void> Function(String reviewId, String title) onDeleteReview;

  @override
  Widget build(BuildContext context) {
    return RetryableStreamBuilder<List<MovieReviewModel>>(
      label: 'reviews',
      subscribe: () => repo.watchRecentReviews(limit: 100),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final reviews = snapshot.data ?? const [];
        if (reviews.isEmpty) {
          return const EmptyStateView(
            icon: Icons.rate_review_outlined,
            title: 'No reviews',
            message: 'Community reviews will appear here.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: reviews.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final review = reviews[index];
            return ListTile(
              tileColor: AppColors.surfaceCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.surfaceBorder),
              ),
              leading: UserAvatar(
                avatarKey: review.authorAvatarKey,
                radius: 18,
              ),
              title: Text(
                '${review.authorName} · ${review.movieTitle} (${review.rating}★)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
              subtitle: Text(
                review.comment,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                ),
              ),
              trailing: IconButton(
                tooltip: 'Delete review',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                ),
                onPressed: () => onDeleteReview(review.id, review.movieTitle),
              ),
            );
          },
        );
      },
    );
  }
}
