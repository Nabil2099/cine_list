import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'mood_option.dart';

class MoodPickerBar extends StatelessWidget {
  const MoodPickerBar({
    super.key,
    required this.moods,
    required this.onMoodTap,
  });

  final List<MoodOption> moods;
  final ValueChanged<MoodOption> onMoodTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: moods.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final mood = moods[index];
          return InkWell(
            onTap: () => onMoodTap(mood),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.softPeriwinkle.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                '${mood.emoji} ${mood.label}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
