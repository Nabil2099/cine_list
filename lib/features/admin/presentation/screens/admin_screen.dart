import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../community/presentation/bloc/community_bloc.dart';
import '../widgets/staff_panel_view.dart';

/// Admin & Moderator panel (`/admin`):
/// - One Admin has full control: manage Moderators, delete/ban users, handle reports & reviews.
/// - Moderators can handle reports and delete offending reviews.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.select<CommunityBloc, bool>((b) => b.state.isAdmin);
    final isModerator = context.select<CommunityBloc, bool>(
      (b) => b.state.isModerator,
    );
    final isStaff = isAdmin || isModerator;

    if (!isStaff) {
      return Scaffold(
        backgroundColor: AppColors.black,
        appBar: AppBar(title: const Text('Moderation Panel')),
        body: EmptyStateView(
          icon: Icons.lock_outline_rounded,
          title: 'Staff Access Required',
          message: 'This panel is restricted to the CineList Creator and Moderators.',
          actionLabel: 'Go Back',
          onAction: () =>
              context.canPop() ? context.pop() : context.go('/discover'),
        ),
      );
    }

    return StaffPanelView(isAdmin: isAdmin);
  }
}
