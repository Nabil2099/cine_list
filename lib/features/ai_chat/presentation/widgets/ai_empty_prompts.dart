import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class AiEmptyPrompts extends StatelessWidget {
  const AiEmptyPrompts({
    super.key,
    required this.isSignedIn,
    required this.watchlistCount,
    required this.prompts,
    required this.onOpenCinemaDna,
    required this.onPromptTap,
  });

  final bool isSignedIn;
  final int watchlistCount;
  final List<String> prompts;
  final VoidCallback onOpenCinemaDna;
  final ValueChanged<String> onPromptTap;

  static const _promptIcons = [
    Icons.auto_awesome_rounded,
    Icons.movie_filter_rounded,
    Icons.nightlight_round,
    Icons.diamond_outlined,
    Icons.bookmark_added_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onOpenCinemaDna,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.pacificBlue.withValues(alpha: 0.22),
                    AppColors.surfaceCard,
                    AppColors.khakiBeige.withValues(alpha: 0.14),
                  ],
                ),
                border: Border.all(
                  color: AppColors.pacificBlue.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.pacificBlue.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.fingerprint_rounded,
                      color: AppColors.pacificBlue,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Cinema DNA & Blind Spots',
                              style: TextStyle(
                                color: AppColors.khakiBeige,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.pacificBlue,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'NEW',
                                style: TextStyle(
                                  color: AppColors.black,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isSignedIn && watchlistCount >= 2
                              ? 'Decode your $watchlistCount saved movies into a taste archetype + unseen blind-spot picks.'
                              : 'Discover your cinephile archetype, taste traits & blind-spot recommendations.',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: AppColors.pacificBlue,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Quick Concierge Prompts',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < prompts.length; i++) ...[
            InkWell(
              onTap: () => onPromptTap(prompts[i]),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: Row(
                  children: [
                    Icon(
                      _promptIcons[i % _promptIcons.length],
                      size: 18,
                      color: AppColors.pacificBlue,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        prompts[i],
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.north_east_rounded,
                      size: 15,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
            if (i < prompts.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
