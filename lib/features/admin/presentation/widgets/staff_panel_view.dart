import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../community/data/repositories/community_repository.dart';
import 'all_reviews_tab.dart';
import 'polls_tab.dart';
import 'reports_tab.dart';
import 'users_tab.dart';

class StaffPanelView extends StatefulWidget {
  const StaffPanelView({super.key, required this.isAdmin});

  final bool isAdmin;

  @override
  State<StaffPanelView> createState() => _StaffPanelViewState();
}

class _StaffPanelViewState extends State<StaffPanelView> {
  final _repo = sl<CommunityRepository>();

  Future<void> _confirmDeleteReview(String reviewId, String title) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text('Delete Review'),
        content: Text('Permanently delete review on "$title"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dCtx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(dCtx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    try {
      await _repo.adminDeleteReview(reviewId);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Review deleted.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _confirmBanAndDeleteUser(String uid, String displayName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text(
          'Delete & Ban User',
          style: TextStyle(color: AppColors.error),
        ),
        content: Text(
          'Delete "$displayName" ($uid), remove all their reviews, and ban them from CineList Community?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dCtx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(dCtx).pop(true),
            child: const Text('Delete & Ban'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    try {
      await _repo.adminDeleteAndBanUser(uid);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('User "$displayName" deleted & banned.')),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _toggleModerator(
    String uid,
    String displayName,
    bool currentlyMod,
  ) async {
    try {
      await _repo.setModerator(uid: uid, makeModerator: !currentlyMod);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              currentlyMod
                  ? 'Removed Moderator role from "$displayName".'
                  : 'Promoted "$displayName" to Moderator.',
            ),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabCount = widget.isAdmin ? 4 : 3;
    final currentUid = context.select<AuthCubit, String?>(
      (c) => c.state.user?.uid,
    );

    return DefaultTabController(
      length: tabCount,
      child: Scaffold(
        backgroundColor: AppColors.black,
        appBar: AppBar(
          backgroundColor: AppColors.black,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/community'),
          ),
          title: Text(
            widget.isAdmin ? 'Creator Moderation Panel' : 'Moderation Panel',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: AppColors.pacificBlue,
            labelColor: AppColors.pacificBlue,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: [
              const Tab(text: 'Reports'),
              const Tab(text: 'Reviews'),
              const Tab(text: 'Polls'),
              if (widget.isAdmin) const Tab(text: 'Users & Mods'),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: TabBarView(
              children: [
                ReportsTab(
                  repo: _repo,
                  isAdmin: widget.isAdmin,
                  onDeleteReview: _confirmDeleteReview,
                  onBanUser: _confirmBanAndDeleteUser,
                ),
                AllReviewsTab(
                  repo: _repo,
                  onDeleteReview: _confirmDeleteReview,
                ),
                PollsTab(repo: _repo, currentUid: currentUid ?? ''),
                if (widget.isAdmin)
                  UsersTab(
                    repo: _repo,
                    currentAdminUid: currentUid,
                    onBanUser: _confirmBanAndDeleteUser,
                    onToggleModerator: _toggleModerator,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
