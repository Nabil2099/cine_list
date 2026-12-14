import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/discover_repository.dart';

class GenreSortButton extends StatelessWidget {
  const GenreSortButton({
    super.key,
    required this.selectedGenreId,
    required this.onTap,
  });

  final int? selectedGenreId;
  final VoidCallback onTap;

  String _label() {
    if (selectedGenreId == null) return 'Sort';
    for (final g in DiscoverGenre.defaults) {
      if (g.id == selectedGenreId) return g.label;
    }
    return 'Sort';
  }

  @override
  Widget build(BuildContext context) {
    final hasGenre = selectedGenreId != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          decoration: BoxDecoration(
            color: AppColors.pacificBlue.withValues(
              alpha: hasGenre ? 0.24 : 0.14,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.pacificBlue.withValues(
                alpha: hasGenre ? 0.85 : 0.65,
              ),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.filter_alt_outlined,
                size: 19,
                color: hasGenre ? AppColors.pacificBlue : AppColors.textPrimary,
              ),
              const SizedBox(width: 6),
              Text(
                _label(),
                style: TextStyle(
                  color: hasGenre
                      ? AppColors.pacificBlue
                      : AppColors.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
