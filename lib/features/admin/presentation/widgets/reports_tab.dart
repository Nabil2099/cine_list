import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/retryable_stream_builder.dart';
import '../../../community/data/models/review_report_model.dart';
import '../../../community/data/repositories/community_repository.dart';

class ReportsTab extends StatelessWidget {
  const ReportsTab({
    super.key,
    required this.repo,
    required this.isAdmin,
    required this.onDeleteReview,
    required this.onBanUser,
  });

  final CommunityRepository repo;
  final bool isAdmin;
  final Future<void> Function(String reviewId, String title) onDeleteReview;
  final Future<void> Function(String uid, String displayName) onBanUser;

  @override
  Widget build(BuildContext context) {
    return RetryableStreamBuilder<List<ReviewReportModel>>(
      label: 'reports',
      subscribe: () => repo.watchReports(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final reports = snapshot.data ?? const [];
        if (reports.isEmpty) {
          return const EmptyStateView(
            icon: Icons.verified_user_outlined,
            title: 'No reports yet',
            message: 'Reported reviews will appear here for moderation.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: reports.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final r = reports[index];
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: r.isPending
                      ? AppColors.error.withValues(alpha: 0.5)
                      : AppColors.surfaceBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          r.reason.label,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: r.isPending
                              ? AppColors.warning.withValues(alpha: 0.18)
                              : AppColors.success.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          r.isPending ? 'Pending' : 'Resolved',
                          style: TextStyle(
                            color: r.isPending
                                ? AppColors.warning
                                : AppColors.success,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${r.reportedAuthorName} on "${r.movieTitle}"',
                    style: const TextStyle(
                      color: AppColors.khakiBeige,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '"${r.reviewComment}"',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13.5,
                    ),
                  ),
                  if (r.details.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Reporter note: ${r.details}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () =>
                            onDeleteReview(r.reviewId, r.movieTitle),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 16,
                          color: AppColors.error,
                        ),
                        label: const Text(
                          'Delete Review',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ),
                      if (isAdmin)
                        OutlinedButton.icon(
                          onPressed: () =>
                              onBanUser(r.reportedUid, r.reportedAuthorName),
                          icon: const Icon(
                            Icons.person_off_outlined,
                            size: 16,
                            color: AppColors.error,
                          ),
                          label: const Text(
                            'Ban User',
                            style: TextStyle(color: AppColors.error),
                          ),
                        ),
                      if (r.isPending)
                        TextButton(
                          onPressed: () => repo.resolveReport(r.id),
                          child: const Text('Dismiss'),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
