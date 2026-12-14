import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auth_gate.dart';
import '../../../../core/widgets/profile_drawer_button.dart';
import '../../../community/presentation/bloc/community_bloc.dart';

class DiscoverHeader extends StatelessWidget {
  const DiscoverHeader({
    super.key,
    required this.isSignedIn,
    required this.greetingName,
    required this.showDrawerButton,
  });

  final bool isSignedIn;
  final String greetingName;
  final bool showDrawerButton;

  @override
  Widget build(BuildContext context) {
    final displayGreeting = isSignedIn ? greetingName : 'Guest';

    return Row(
      children: [
        if (showDrawerButton) ...[
          const ProfileDrawerButton(),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, $displayGreeting 👋',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 2),
              Text(
                'What are we watching today?',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Builder(
          builder: (context) {
            final unreadCount = context.select<CommunityBloc, int>(
              (b) => b.state.unreadNotificationCount,
            );
            return IconButton(
              tooltip: 'Notifications',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () async {
                final allowed = await AuthGate.requireAuth(
                  context,
                  actionLabel: 'view notifications',
                );
                if (!allowed || !context.mounted) return;
                context.push('/notifications');
              },
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: unreadCount > 0
                            ? AppColors.error.withValues(alpha: 0.6)
                            : AppColors.surfaceBorder,
                      ),
                    ),
                    child: Icon(
                      unreadCount > 0
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: unreadCount > 0
                          ? AppColors.error
                          : AppColors.khakiBeige,
                      size: 20,
                    ),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.black,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          unreadCount > 9 ? '9+' : '$unreadCount',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
