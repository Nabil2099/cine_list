import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class PosterFallback extends StatelessWidget {
  const PosterFallback({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceCard,
      child: Semantics(
        label: 'No poster available',
        child: const Center(
          child: Icon(
            Icons.local_movies_outlined,
            color: AppColors.textMuted,
            size: 30,
          ),
        ),
      ),
    );
  }
}
