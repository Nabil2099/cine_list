import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class ReviewRatingPicker extends StatelessWidget {
  const ReviewRatingPicker({
    super.key,
    required this.rating,
    required this.ratingLabel,
    required this.onChanged,
  });
  final int? rating;
  final String ratingLabel;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
    decoration: BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.surfaceBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 6,
          children: [
            const Text(
              'Your Rating',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              ratingLabel,
              style: TextStyle(
                color: rating != null
                    ? AppColors.starAmber
                    : AppColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final starValue = index + 1;
            final filled = (rating ?? 0) >= starValue;
            return Flexible(
              child: SizedBox(
                width: 54,
                height: 48,
                child: IconButton(
                  tooltip: 'Rate $starValue out of 5',
                  padding: EdgeInsets.zero,
                  onPressed: () => onChanged(starValue),
                  icon: Icon(
                    filled ? Icons.star_rounded : Icons.star_border_rounded,
                    color: filled ? AppColors.starAmber : AppColors.textMuted,
                    size: 38,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    ),
  );
}
