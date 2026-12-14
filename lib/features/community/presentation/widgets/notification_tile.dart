import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/routing/movie_details_route.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/movie_summary.dart';
import '../../data/models/app_notification_model.dart';
import '../bloc/community_bloc.dart';
import 'type_badge.dart';
import 'user_avatar_widget.dart';
import 'user_profile_dialog.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.item,
    required this.state,
    required this.isFollowingActor,
  });
  final AppNotificationModel item;
  final CommunityState state;
  final bool isFollowingActor;
  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${(diff.inDays / 7).floor()}w';
  }

  @override
  Widget build(BuildContext context) {
    final actorProfile = state.userProfilesByUid[item.actorUid];
    final actorName = actorProfile?.displayName ?? item.actorName;

    return InkWell(
      onTap: () {
        if (item.movieId != null && item.movieId! > 0) {
          MovieDetailsRoute.push(
            context,
            movieId: item.movieId!,
            initialMovie: MovieSummary(
              id: item.movieId!,
              title: item.movieTitle ?? 'Movie',
            ),
          );
        } else {
          UserProfileDialog.show(
            context,
            uid: item.actorUid,
            fallbackName: actorName,
            fallbackAvatarKey: item.actorAvatarKey,
          );
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: item.isRead
              ? AppColors.surfaceCard
              : AppColors.pacificBlue.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: item.isRead
                ? AppColors.surfaceBorder
                : AppColors.pacificBlue.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => UserProfileDialog.show(
                context,
                uid: item.actorUid,
                fallbackName: actorName,
                fallbackAvatarKey: item.actorAvatarKey,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  UserAvatar(
                    avatarKey: actorProfile?.avatarKey ?? item.actorAvatarKey,
                    photoBase64: actorProfile?.photoBase64,
                    reputation: actorProfile?.reputation ?? 0,
                    isAdmin: state.adminUids.contains(item.actorUid),
                    isModerator: state.moderatorUids.contains(item.actorUid),
                    radius: 21,
                  ),
                  Positioned(
                    right: -3,
                    bottom: -3,
                    child: TypeBadge(type: item.type),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13.5,
                        height: 1.35,
                      ),
                      children: [
                        TextSpan(
                          text: actorName,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(text: _actionCopy(item)),
                        if (item.movieTitle != null &&
                            item.movieTitle!.isNotEmpty)
                          TextSpan(
                            text: item.movieTitle,
                            style: const TextStyle(
                              color: AppColors.khakiBeige,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        TextSpan(
                          text: '  ${_relativeTime(item.createdAt)}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (item.snippet != null &&
                      item.snippet!.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.type == AppNotificationType.reply
                          ? '"${item.snippet!.trim()}"'
                          : item.snippet!.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (item.type == AppNotificationType.follow) ...[
              const SizedBox(width: 10),
              isFollowingActor
                  ? OutlinedButton(
                      onPressed: () => context.read<CommunityBloc>().add(
                        CommunityFollowToggled(item.actorUid),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: const BorderSide(color: AppColors.surfaceBorder),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Following',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : FilledButton(
                      onPressed: () => context.read<CommunityBloc>().add(
                        CommunityFollowToggled(item.actorUid),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.pacificBlue,
                        foregroundColor: AppColors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Follow Back',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
            ],
          ],
        ),
      ),
    );
  }

  String _actionCopy(AppNotificationModel item) {
    switch (item.type) {
      case AppNotificationType.follow:
        return ' started following you.';
      case AppNotificationType.reply:
        return ' replied to your review of ';
      case AppNotificationType.like:
        return item.movieTitle != null
            ? ' liked your review of '
            : ' liked your curated list.';
    }
  }
}
