import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../bloc/community_bloc.dart';
import '../widgets/notification_tile.dart';

/// Instagram-style Activity / Notifications screen (`/notifications`).
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CommunityBloc>().add(
          const CommunityNotificationsMarkedRead(),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/discover'),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: BlocBuilder<CommunityBloc, CommunityState>(
              builder: (context, state) {
                final items = state.notifications;
                if (items.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.favorite_border_rounded,
                    title: 'No notifications yet',
                    message: 'New notifications are paused. You can still read previous activity here.',
                  );
                }

                final following =
                    state.profile?.followingUids.toSet() ?? const <String>{};

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return NotificationTile(
                      item: item,
                      state: state,
                      isFollowingActor: following.contains(item.actorUid),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
