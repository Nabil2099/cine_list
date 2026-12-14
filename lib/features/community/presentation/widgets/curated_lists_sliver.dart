import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../shared/widgets/movie_poster.dart';
import '../../data/models/curated_list_model.dart';
import '../bloc/community_bloc.dart';
import 'user_avatar_widget.dart';

class CuratedListsSliver extends StatelessWidget {
  const CuratedListsSliver({
    super.key,
    required this.state,
    required this.currentUid,
    required this.savedMovieIds,
    required this.onToggleLike,
    required this.onDelete,
    required this.onSaveAll,
    required this.onCloneList,
    required this.onOpenMovie,
  });

  final CommunityState state;
  final String? currentUid;
  final Set<int> savedMovieIds;
  final ValueChanged<CuratedListModel> onToggleLike;
  final ValueChanged<String> onDelete;
  final Future<void> Function(List<CuratedListMovie> movies) onSaveAll;
  final Future<void> Function(CuratedListModel list) onCloneList;
  final ValueChanged<CuratedListMovie> onOpenMovie;

  @override
  Widget build(BuildContext context) {
    final lists = state.curatedLists;
    if (lists.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyStateView(
          icon: Icons.collections_bookmark_outlined,
          title: 'No curated lists yet',
          message: 'Select a custom collection in Watchlist and tap "Share to Community" to publish your first list!',
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      sliver: SliverList.separated(
        itemCount: lists.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final list = lists[index];
          final authorProfile = state.userProfilesByUid[list.authorUid];
          final isOwner = list.authorUid == currentUid;
          final canDelete = isOwner || state.isStaff;
          final unsavedCount = list.movies
              .where((m) => !savedMovieIds.contains(m.mediaKey))
              .length;

          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.surfaceBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    UserAvatar(
                      avatarKey:
                          authorProfile?.avatarKey ?? list.authorAvatarKey,
                      photoBase64: authorProfile?.photoBase64,
                      reputation: authorProfile?.reputation ?? 0,
                      isAdmin: state.adminUids.contains(list.authorUid),
                      isModerator: state.moderatorUids.contains(list.authorUid),
                      radius: 17,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            list.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.khakiBeige,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'by ${authorProfile?.displayName ?? list.authorName} · ${list.movies.length} movies',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (canDelete)
                      IconButton(
                        onPressed: () => onDelete(list.id),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: AppColors.error,
                        ),
                        tooltip: 'Delete list',
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                if (list.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    list.description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                SizedBox(
                  height: 92,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: list.movies.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, mIdx) {
                      final movie = list.movies[mIdx];
                      return InkWell(
                        onTap: () => onOpenMovie(movie),
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 60,
                          child: MoviePoster(
                            posterPath: movie.posterPath,
                            width: 60,
                            height: 90,
                            borderRadius: 8,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    InkWell(
                      onTap: () => onToggleLike(list),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: list.isLikedBy(currentUid)
                              ? AppColors.khakiBeige.withValues(alpha: 0.16)
                              : AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: list.isLikedBy(currentUid)
                                ? AppColors.khakiBeige.withValues(alpha: 0.5)
                                : AppColors.surfaceBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              list.isLikedBy(currentUid)
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 14,
                              color: list.isLikedBy(currentUid)
                                  ? AppColors.khakiBeige
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${list.likedBy.length}',
                              style: TextStyle(
                                color: list.isLikedBy(currentUid)
                                    ? AppColors.khakiBeige
                                    : AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      onPressed: () => onCloneList(list),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.softPeriwinkle,
                        side: BorderSide(
                          color: AppColors.softPeriwinkle.withValues(
                            alpha: 0.45,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.copy_all_rounded, size: 14),
                      label: const Text(
                        'Clone List',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: unsavedCount > 0
                          ? () => onSaveAll(list.movies)
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.pacificBlue,
                        foregroundColor: AppColors.black,
                        disabledBackgroundColor: AppColors.surfaceElevated,
                        disabledForegroundColor: AppColors.textMuted,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: Icon(
                        unsavedCount > 0
                            ? Icons.bookmark_add_outlined
                            : Icons.check_rounded,
                        size: 15,
                      ),
                      label: Text(
                        unsavedCount > 0
                            ? 'Save All ($unsavedCount)'
                            : 'All Saved',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
