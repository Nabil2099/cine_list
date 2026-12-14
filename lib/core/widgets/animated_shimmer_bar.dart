import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AnimatedShimmerBar extends StatelessWidget {
  const AnimatedShimmerBar({super.key, required this.controller});

  final Animation<double> controller;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 4,
        width: double.infinity,
        color: AppColors.surfaceElevated,
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            return FractionallySizedBox(
              alignment: Alignment(-1.0 + (controller.value * 2.0), 0),
              widthFactor: 0.38,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.pacificBlue,
                      AppColors.softPeriwinkle,
                      AppColors.khakiBeige,
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
