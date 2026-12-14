import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auth_gate.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/retryable_stream_builder.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../data/models/community_poll_model.dart';
import '../../data/repositories/community_repository.dart';
import '../bloc/community_bloc.dart';
import '../widgets/full_poll_card.dart';

/// Dedicated screen for browsing and voting in Community Polls (`/polls`).
class CommunityPollsScreen extends StatelessWidget {
  const CommunityPollsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUid = context.select<AuthCubit, String?>(
      (c) => c.state.user?.uid,
    );
    final isStaff = context.select<CommunityBloc, bool>((b) => b.state.isStaff);
    final pinnedPoll = context.select<CommunityBloc, CommunityPollModel?>(
      (b) => b.state.pinnedPoll,
    );
    final repo = sl<CommunityRepository>();

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/community'),
        ),
        title: const Text(
          'Community Polls',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          if (isStaff)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton.icon(
                onPressed: () => context.push('/admin'),
                icon: const Icon(
                  Icons.add_chart_rounded,
                  size: 16,
                  color: AppColors.pacificBlue,
                ),
                label: const Text(
                  'Manage',
                  style: TextStyle(
                    color: AppColors.pacificBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxContentWidth,
          ),
          child: RetryableStreamBuilder<List<CommunityPollModel>>(
            label: 'polls',
            subscribe: () => repo.watchPolls(),
            builder: (context, snapshot) {
              final streamedPolls = snapshot.data;
              final polls = (streamedPolls != null && streamedPolls.isNotEmpty)
                  ? streamedPolls
                  : [?pinnedPoll];

              if (snapshot.connectionState == ConnectionState.waiting &&
                  polls.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (polls.isEmpty) {
                return const EmptyStateView(
                  icon: Icons.poll_outlined,
                  title: 'No community polls yet',
                  message: 'Check back soon for weekly movie polls and community showdowns!',
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                itemCount: polls.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final rawPoll = polls[index];
                  final effectivePoll =
                      (pinnedPoll != null && pinnedPoll.id == rawPoll.id)
                      ? pinnedPoll
                      : rawPoll;

                  return FullPollCard(
                    poll: effectivePoll,
                    isFeatured: index == 0 && effectivePoll.isPinned,
                    currentUid: currentUid,
                    onVote: (optionIndex) async {
                      final allowed = await AuthGate.requireAuth(
                        context,
                        actionLabel: 'vote in Community Polls',
                      );
                      if (!allowed || !context.mounted) return;
                      context.read<CommunityBloc>().add(
                        CommunityPollVoted(
                          pollId: effectivePoll.id,
                          optionIndex: optionIndex,
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
