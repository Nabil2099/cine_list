import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'showcase_row.dart';

class HeroShowcaseCard extends StatelessWidget {
  const HeroShowcaseCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.pacificBlue.withValues(alpha: 0.12),
            blurRadius: 36,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.movie_creation_outlined,
                color: AppColors.khakiBeige,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Inside CineList',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Live Sync',
                  style: TextStyle(
                    color: AppColors.success,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const ShowcaseRow(
            icon: Icons.local_movies_rounded,
            color: AppColors.pacificBlue,
            title: 'Discover & Upcoming',
            subtitle: 'Trending, Now Playing, Upcoming & Genre chips',
          ),
          const SizedBox(height: 12),
          const ShowcaseRow(
            icon: Icons.casino_rounded,
            color: AppColors.khakiBeige,
            title: 'Tonight\'s Pick & Collections',
            subtitle: 'Randomize movie night & organize custom lists',
          ),
          const SizedBox(height: 12),
          const ShowcaseRow(
            icon: Icons.auto_awesome_rounded,
            color: AppColors.softPeriwinkle,
            title: 'AI Mood Concierge',
            subtitle: 'Instant Gemini picks based on your ratings',
          ),
          const SizedBox(height: 12),
          const ShowcaseRow(
            icon: Icons.rate_review_rounded,
            color: AppColors.pacificBlue,
            title: 'Community Reviews',
            subtitle: 'Share takes, upvote helpful reviews & view profiles',
          ),
        ],
      ),
    );
  }
}
