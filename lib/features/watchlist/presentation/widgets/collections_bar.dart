import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../community/data/models/curated_list_model.dart';
import '../../../community/presentation/bloc/community_bloc.dart';
import '../../data/models/watchlist_movie_model.dart';
import '../cubit/watchlist_cubit.dart';
import '../cubit/watchlist_state.dart';
import 'collection_chip.dart';
import 'collection_picker_sheet.dart';
import 'publish_curated_list_dialog.dart';

class CollectionsBar extends StatelessWidget {
  const CollectionsBar({super.key, required this.state});

  final WatchlistState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WatchlistCubit>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          CollectionChip(
            label: 'All',
            selected: state.selectedCollectionId == null,
            onTap: () => cubit.selectCollection(null),
          ),
          ...state.collections.map((col) {
            final selected = state.selectedCollectionId == col.id;
            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: CollectionChip(
                label: '${col.name} (${col.movieIds.length})',
                selected: selected,
                onTap: () => cubit.selectCollection(col.id),
                onLongPress: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (dCtx) => AlertDialog(
                      title: const Text('Delete Collection'),
                      content: Text('Delete "${col.name}"?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dCtx).pop(false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.error,
                          ),
                          onPressed: () => Navigator.of(dCtx).pop(true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await cubit.deleteCollection(col.id, name: col.name);
                  }
                },
              ),
            );
          }),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: ActionChip(
              avatar: const Icon(
                Icons.add_rounded,
                size: 16,
                color: AppColors.pacificBlue,
              ),
              label: const Text('New List'),
              labelStyle: const TextStyle(
                color: AppColors.pacificBlue,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              backgroundColor: AppColors.surfaceCard,
              side: BorderSide(
                color: AppColors.pacificBlue.withValues(alpha: 0.4),
              ),
              onPressed: () => CreateCollectionDialog.show(context),
            ),
          ),
          if (state.selectedCollection != null &&
              state.selectedCollection!.movieIds.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ActionChip(
                avatar: const Icon(
                  Icons.public_rounded,
                  size: 16,
                  color: AppColors.khakiBeige,
                ),
                label: const Text('Share to Community'),
                labelStyle: const TextStyle(
                  color: AppColors.khakiBeige,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: AppColors.surfaceCard,
                side: BorderSide(
                  color: AppColors.khakiBeige.withValues(alpha: 0.45),
                ),
                onPressed: () async {
                  final col = state.selectedCollection!;
                  final byId = {for (final m in state.movies) m.mediaKey: m};
                  final movies = col.movieIds
                      .map((id) => byId[id])
                      .whereType<WatchlistMovieModel>()
                      .map(
                        (m) => CuratedListMovie(
                          mediaType: m.mediaType,
                          movieId: m.movieId,
                          title: m.title,
                          posterPath: m.posterPath,
                        ),
                      )
                      .toList();
                  if (movies.isEmpty) return;

                  final description = await showDialog<String>(
                    context: context,
                    builder: (_) => PublishCuratedListDialog(
                      collectionName: col.name,
                      movieCount: movies.length,
                    ),
                  );

                  if (description != null && context.mounted) {
                    context.read<CommunityBloc>().add(
                      CommunityCuratedListPublished(
                        collectionId: col.id,
                        title: col.name,
                        description: description,
                        movies: movies,
                      ),
                    );
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            'Published "${col.name}" to Community Lists! Future changes will auto-sync.',
                          ),
                        ),
                      );
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
