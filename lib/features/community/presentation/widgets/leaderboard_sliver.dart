import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../bloc/community_bloc.dart';
import 'leaderboard_row.dart';
import 'user_profile_dialog.dart';

class LeaderboardSliver extends StatelessWidget {
  const LeaderboardSliver({
    super.key,
    required this.state,
    required this.currentUid,
    required this.onToggleFollow,
  });

  final CommunityState state;
  final String? currentUid;
  final ValueChanged<String> onToggleFollow;

  @override
  Widget build(BuildContext context) {
    final leaderboard = state.leaderboard;
    if (leaderboard.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyStateView(
          icon: Icons.leaderboard_outlined,
          title: 'No ranked users yet',
          message: 'Members will appear here as soon as profiles load.',
        ),
      );
    }

    final reviewCounts = <String, int>{};
    for (final review in state.reviews) {
      reviewCounts.update(review.uid, (c) => c + 1, ifAbsent: () => 1);
    }

    final myIndex = currentUid == null
        ? -1
        : leaderboard.indexWhere((u) => u.uid == currentUid);

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      sliver: SliverList.separated(
        itemCount: leaderboard.length + (myIndex >= 0 ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (myIndex >= 0 && index == 0) {
            final me = leaderboard[myIndex];
            final myTier = me.tier;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.pacificBlue.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.pacificBlue.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  Icon(myTier.icon, color: AppColors.pacificBlue, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your Rank: #${myIndex + 1} · ${myTier.label}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${me.reputation} pts',
                    style: const TextStyle(
                      color: AppColors.pacificBlue,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            );
          }

          final userIndex = myIndex >= 0 ? index - 1 : index;
          final user = leaderboard[userIndex];
          final rank = userIndex + 1;
          final isSelf = user.uid == currentUid;
          final isFollowing = state.profile?.isFollowing(user.uid) ?? false;

          return LeaderboardRow(
            rank: rank,
            profile: user,
            reviewCount: reviewCounts[user.uid] ?? 0,
            isSelf: isSelf,
            isAdmin: state.adminUids.contains(user.uid),
            isModerator: state.moderatorUids.contains(user.uid),
            isFollowing: isFollowing,
            onToggleFollow: isSelf ? null : () => onToggleFollow(user.uid),
            onTap: () => UserProfileDialog.show(
              context,
              uid: user.uid,
              fallbackName: user.displayName,
              fallbackAvatarKey: user.avatarKey,
            ),
          );
        },
      ),
    );
  }
}
