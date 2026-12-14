import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/movie_poster.dart';
import '../../data/models/curated_list_model.dart';
import 'user_avatar_widget.dart';

class FollowedListCard extends StatelessWidget {
  const FollowedListCard({
    super.key,
    required this.list,
    required this.authorName,
    required this.authorAvatarKey,
    this.authorPhotoBase64,
    this.authorReputation = 0,
    required this.onClone,
    required this.onOpenMovie,
  });

  final CuratedListModel list;
  final String authorName;
  final String authorAvatarKey;
  final String? authorPhotoBase64;
  final int authorReputation;
  final VoidCallback onClone;
  final ValueChanged<CuratedListMovie> onOpenMovie;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(
                avatarKey: authorAvatarKey,
                photoBase64: authorPhotoBase64,
                reputation: authorReputation,
                radius: 17,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$authorName published a list',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11.5,
                      ),
                    ),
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
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: onClone,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.softPeriwinkle,
                  side: BorderSide(
                    color: AppColors.softPeriwinkle.withValues(alpha: 0.45),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.copy_all_rounded, size: 14),
                label: const Text(
                  'Clone',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 86,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: list.movies.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final m = list.movies[idx];
                return InkWell(
                  onTap: () => onOpenMovie(m),
                  borderRadius: BorderRadius.circular(8),
                  child: MoviePoster(
                    posterPath: m.posterPath,
                    width: 58,
                    height: 86,
                    borderRadius: 8,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
