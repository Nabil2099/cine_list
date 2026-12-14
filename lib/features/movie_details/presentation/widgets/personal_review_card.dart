import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../watchlist/data/models/watchlist_movie_model.dart';

class PersonalReviewCard extends StatelessWidget {
  const PersonalReviewCard({
    super.key,
    required this.savedItem,
    required this.onEdit,
  });

  final WatchlistMovieModel savedItem;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final hasNote =
        savedItem.userNote != null && savedItem.userNote!.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.pacificBlue.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.rate_review_outlined,
            color: AppColors.pacificBlue,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  savedItem.userRating != null
                      ? 'Your Rating: ★ ${savedItem.userRating}/5'
                      : 'Add Your Rating & Note',
                  style: const TextStyle(
                    color: AppColors.khakiBeige,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (hasNote) ...[
                  const SizedBox(height: 4),
                  Text(
                    savedItem.userNote!.trim(),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
          TextButton(
            onPressed: onEdit,
            child: Text(savedItem.userRating != null ? 'Edit' : 'Rate'),
          ),
        ],
      ),
    );
  }
}
