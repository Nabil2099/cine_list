import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/user_profile_model.dart';
import 'user_avatar_widget.dart';

class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({
    super.key,
    required this.rank,
    required this.profile,
    required this.reviewCount,
    required this.isSelf,
    required this.isAdmin,
    required this.isModerator,
    required this.isFollowing,
    required this.onToggleFollow,
    required this.onTap,
  });

  final int rank;
  final UserProfileModel profile;
  final int reviewCount;
  final bool isSelf;
  final bool isAdmin;
  final bool isModerator;
  final bool isFollowing;
  final VoidCallback? onToggleFollow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tier = ReputationTier.fromPoints(profile.reputation);
    final isTopThree = rank <= 3;
    final rankTint = switch (rank) {
      1 => AppColors.starAmber,
      2 => const Color(0xFFC0C7D1),
      3 => const Color(0xFFCD8B5B),
      _ => AppColors.textMuted,
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: rank == 1
                ? rankTint.withValues(alpha: 0.5)
                : AppColors.surfaceBorder,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isTopThree
                    ? rankTint.withValues(alpha: 0.18)
                    : AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isTopThree
                      ? rankTint.withValues(alpha: 0.65)
                      : AppColors.surfaceBorder,
                ),
              ),
              child: Text(
                '#$rank',
                style: TextStyle(
                  color: isTopThree ? rankTint : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            UserAvatar(
              avatarKey: profile.avatarKey,
              photoBase64: profile.photoBase64,
              reputation: profile.reputation,
              isAdmin: isAdmin,
              isModerator: isModerator,
              radius: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          profile.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (isSelf) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.pacificBlue.withValues(
                              alpha: 0.16,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'You',
                            style: TextStyle(
                              color: AppColors.pacificBlue,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                      if (isAdmin || isModerator) ...[
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color:
                                (isAdmin
                                        ? AppColors.creatorEmerald
                                        : AppColors.pacificBlue)
                                    .withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isAdmin) ...[
                                const CreatorEmblemIcon(size: 11),
                                const SizedBox(width: 3),
                              ],
                              Text(
                                isAdmin ? 'Creator' : 'Mod',
                                style: TextStyle(
                                  color: isAdmin
                                      ? AppColors.creatorEmerald
                                      : AppColors.pacificBlue,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(tier.icon, size: 12, color: tier.color),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${tier.label} · ${profile.reputation} pts · $reviewCount ${reviewCount == 1 ? 'review' : 'reviews'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: tier.color,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (onToggleFollow != null) ...[
              const SizedBox(width: 8),
              IconButton(
                onPressed: onToggleFollow,
                tooltip: isFollowing ? 'Unfollow' : 'Follow',
                icon: Icon(
                  isFollowing
                      ? Icons.check_circle_rounded
                      : Icons.person_add_alt_1_rounded,
                  color: isFollowing
                      ? AppColors.pacificBlue
                      : AppColors.textSecondary,
                  size: 20,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
