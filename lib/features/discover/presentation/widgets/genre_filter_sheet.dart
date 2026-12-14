import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/discover_repository.dart';
import '../bloc/discover_bloc.dart';
import 'genre_sheet_chip.dart';

abstract final class GenreFilterSheet {
  static Future<void> show(
    BuildContext context, {
    required TextEditingController searchController,
    required DiscoverCategory selectedCategory,
    required int? selectedGenreId,
  }) async {
    final bloc = context.read<DiscoverBloc>();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceBorder,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.filter_alt_outlined,
                      color: AppColors.pacificBlue,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Filter by Genre',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Showing ${selectedCategory.label} movies',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selectedGenreId != null)
                      TextButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          searchController.clear();
                          bloc.add(const DiscoverGenreSelected(null));
                        },
                        child: const Text(
                          'Reset',
                          style: TextStyle(
                            color: AppColors.pacificBlue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: [
                    GenreSheetChip(
                      label: 'All Genres',
                      selected: selectedGenreId == null,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        searchController.clear();
                        bloc.add(const DiscoverGenreSelected(null));
                      },
                    ),
                    for (final genre in DiscoverGenre.defaults)
                      GenreSheetChip(
                        label: genre.label,
                        selected: selectedGenreId == genre.id,
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          searchController.clear();
                          bloc.add(DiscoverGenreSelected(genre.id));
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
