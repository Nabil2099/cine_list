import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class PollOptionTile extends StatelessWidget {
  const PollOptionTile({
    super.key,
    required this.label,
    required this.percentage,
    required this.votes,
    required this.selected,
    required this.showResults,
    required this.onTap,
  });

  final String label;
  final double percentage;
  final int votes;
  final bool selected;
  final bool showResults;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pctLabel = '${(percentage * 100).round()}%';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.pacificBlue : AppColors.surfaceBorder,
            width: selected ? 1.4 : 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            if (showResults)
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: percentage.clamp(0.0, 1.0),
                  child: Container(
                    color:
                        (selected ? AppColors.pacificBlue : AppColors.textMuted)
                            .withValues(alpha: selected ? 0.22 : 0.12),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 17,
                    color: selected
                        ? AppColors.pacificBlue
                        : AppColors.textMuted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: selected
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontSize: 13.5,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (showResults) ...[
                    const SizedBox(width: 8),
                    Text(
                      '$pctLabel ($votes)',
                      style: TextStyle(
                        color: selected
                            ? AppColors.pacificBlue
                            : AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
