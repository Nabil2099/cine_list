import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class PosterPlaceholder extends StatelessWidget {
  const PosterPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surfaceCard,
            AppColors.dustyLavender.withValues(alpha: 0.25),
          ],
        ),
      ),
      child: const Center(
        child: Icon(Icons.movie_outlined, color: AppColors.textMuted, size: 28),
      ),
    );
  }
}
