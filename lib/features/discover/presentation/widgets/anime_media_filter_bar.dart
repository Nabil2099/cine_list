import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/discover_repository.dart';

class AnimeMediaFilterBar extends StatelessWidget {
  const AnimeMediaFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final AnimeMediaFilter selected;
  final ValueChanged<AnimeMediaFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'Japanese Anime:',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 8),
        for (final filter in AnimeMediaFilter.values) ...[
          ChoiceChip(
            label: Text(filter.label),
            selected: selected == filter,
            onSelected: (_) => onSelected(filter),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            selectedColor: AppColors.pacificBlue.withValues(alpha: 0.2),
            backgroundColor: AppColors.surfaceCard,
            side: BorderSide(
              color: selected == filter
                  ? AppColors.pacificBlue
                  : AppColors.surfaceBorder,
            ),
            labelStyle: TextStyle(
              color: selected == filter
                  ? AppColors.pacificBlue
                  : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
            showCheckmark: false,
          ),
          const SizedBox(width: 6),
        ],
      ],
    );
  }
}
