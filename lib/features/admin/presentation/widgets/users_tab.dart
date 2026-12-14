import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/retryable_stream_builder.dart';
import '../../../community/data/models/user_profile_model.dart';
import '../../../community/data/repositories/community_repository.dart';
import '../../../community/presentation/widgets/user_avatar_widget.dart';

class UsersTab extends StatelessWidget {
  const UsersTab({
    super.key,
    required this.repo,
    required this.currentAdminUid,
    required this.onBanUser,
    required this.onToggleModerator,
  });

  final CommunityRepository repo;
  final String? currentAdminUid;
  final Future<void> Function(String uid, String displayName) onBanUser;
  final Future<void> Function(String uid, String displayName, bool currentlyMod)
  onToggleModerator;

  @override
  Widget build(BuildContext context) {
    return RetryableStreamBuilder<Set<String>>(
      label: 'users',
      subscribe: () => repo.watchModeratorUids(),
      builder: (context, modSnap) {
        final modUids = modSnap.data ?? const <String>{};

        return RetryableStreamBuilder<List<UserProfileModel>>(
          label: 'users',
          subscribe: () => repo.watchAllUsers(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final users = snapshot.data ?? const [];
            if (users.isEmpty) {
              return const EmptyStateView(
                icon: Icons.people_outline_rounded,
                title: 'No user profiles',
                message: 'Registered user profiles will appear here.',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: users.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final u = users[index];
                final isSelfAdmin = u.uid == currentAdminUid;
                final isMod = modUids.contains(u.uid);

                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.surfaceBorder),
                  ),
                  child: Row(
                    children: [
                      UserAvatar(
                        avatarKey: u.avatarKey,
                        photoBase64: u.photoBase64,
                        reputation: u.reputation,
                        isAdmin: isSelfAdmin,
                        isModerator: isMod,
                        radius: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  u.displayName,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (isSelfAdmin)
                                  const Text(
                                    'Creator',
                                    style: TextStyle(
                                      color: AppColors.creatorEmerald,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  )
                                else if (isMod)
                                  const Text(
                                    'Moderator',
                                    style: TextStyle(
                                      color: AppColors.pacificBlue,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${u.reputation} pts · UID: ${u.uid}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isSelfAdmin) ...[
                        IconButton(
                          tooltip: isMod
                              ? 'Remove Moderator'
                              : 'Make Moderator',
                          icon: Icon(
                            isMod
                                ? Icons.gavel_rounded
                                : Icons.add_moderator_outlined,
                            color: isMod
                                ? AppColors.pacificBlue
                                : AppColors.textSecondary,
                          ),
                          onPressed: () =>
                              onToggleModerator(u.uid, u.displayName, isMod),
                        ),
                        IconButton(
                          tooltip: 'Delete & Ban User',
                          icon: const Icon(
                            Icons.person_off_outlined,
                            color: AppColors.error,
                          ),
                          onPressed: () => onBanUser(u.uid, u.displayName),
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
