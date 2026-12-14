import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../community/data/models/user_profile_model.dart';

class KarmaRankCard extends StatelessWidget {
  const KarmaRankCard({super.key, required this.profile});

  final UserProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final tier = profile.tier;
    final next = tier.nextTier;
    final progress = tier.progressToNext(profile.reputation);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tier.color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: tier.color.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(tier.icon, color: tier.color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rank: ${tier.label}',
                      style: TextStyle(
                        color: tier.color,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      next == null
                          ? 'Highest CineList rank unlocked!'
                          : '${next.minPoints - profile.reputation} pts to ${next.label}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: Text(
                  '${profile.reputation} Karma',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: AppColors.surfaceElevated,
              color: tier.color,
            ),
          ),
        ],
      ),
    );
  }
}
