import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class CollectionChip extends StatelessWidget {
  const CollectionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.softPeriwinkle.withValues(alpha: 0.22),
        backgroundColor: AppColors.surfaceCard,
        side: BorderSide(
          color: selected ? AppColors.softPeriwinkle : AppColors.surfaceBorder,
        ),
        labelStyle: TextStyle(
          color: selected ? AppColors.textPrimary : AppColors.textSecondary,
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}
