import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.iconColor = AppColors.textPrimary,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String tooltip;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.black.withValues(alpha: 0.58),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.surfaceBorder.withValues(alpha: 0.9),
            ),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
      ),
    );
  }
}
