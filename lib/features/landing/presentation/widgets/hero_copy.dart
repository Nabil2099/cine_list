import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class HeroCopy extends StatelessWidget {
  const HeroCopy({
    super.key,
    required this.onSignIn,
    required this.onGetStarted,
    this.onBrowseAsGuest,
  });

  final VoidCallback onSignIn;
  final VoidCallback onGetStarted;
  final VoidCallback? onBrowseAsGuest;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.pacificBlue.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: AppColors.pacificBlue.withValues(alpha: 0.4),
            ),
          ),
          child: const Text(
            'TMDB · GEMINI AI · REAL-TIME WATCHLIST',
            style: TextStyle(
              color: AppColors.pacificBlue,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Discover, Track & Discuss Every Film You Love.',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            height: 1.12,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'CineList brings together smart TMDB discovery, custom watchlist collections, AI-powered mood recommendations, streaming availability, and a community of film lovers—all in one dark cinematic hub.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15.5,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: onGetStarted,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 15,
                ),
              ),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Start Your Watchlist'),
            ),
            OutlinedButton(
              onPressed: onSignIn,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 15,
                ),
              ),
              child: const Text('I Already Have an Account'),
            ),
            if (onBrowseAsGuest != null)
              TextButton.icon(
                onPressed: onBrowseAsGuest,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                ),
                icon: const Icon(Icons.explore_outlined, size: 18),
                label: const Text('Explore as Guest'),
              ),
          ],
        ),
      ],
    );
  }
}
