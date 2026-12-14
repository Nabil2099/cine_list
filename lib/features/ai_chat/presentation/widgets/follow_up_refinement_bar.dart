import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class FollowUpRefinementBar extends StatelessWidget {
  const FollowUpRefinementBar({super.key, required this.onSelect});

  final ValueChanged<String> onSelect;

  static const _refinements = [
    ('⏱️ Shorter (<100m)', 'Give me shorter options under 100 minutes.'),
    ('💎 Hidden Gems', 'Give me deeper, underrated hidden gems instead.'),
    (
      '🎌 Anime Version',
      'Recommend Japanese anime films or series with this same vibe.',
    ),
    (
      '🎲 Surprise Me',
      'Surprise me with one bold wildcard pick and why it works.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final item in _refinements) ...[
              ActionChip(
                label: Text(
                  item.$1,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: AppColors.surfaceCard,
                side: BorderSide(
                  color: AppColors.pacificBlue.withValues(alpha: 0.35),
                ),
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                onPressed: () => onSelect(item.$2),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }
}
