import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/community_poll_model.dart';
import 'poll_option_tile.dart';

class FullPollCard extends StatelessWidget {
  const FullPollCard({
    super.key,
    required this.poll,
    required this.isFeatured,
    required this.currentUid,
    required this.onVote,
  });

  final CommunityPollModel poll;
  final bool isFeatured;
  final String? currentUid;
  final ValueChanged<int> onVote;

  @override
  Widget build(BuildContext context) {
    final selectedIndex = poll.selectedOptionFor(currentUid);
    final totalVotes = poll.totalVotes;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isFeatured
              ? AppColors.pacificBlue.withValues(alpha: 0.5)
              : AppColors.surfaceBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color:
                      (isFeatured
                              ? AppColors.pacificBlue
                              : AppColors.khakiBeige)
                          .withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.poll_rounded,
                      size: 14,
                      color: isFeatured
                          ? AppColors.pacificBlue
                          : AppColors.khakiBeige,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isFeatured ? 'Weekly Poll' : 'Community Poll',
                      style: TextStyle(
                        color: isFeatured
                            ? AppColors.pacificBlue
                            : AppColors.khakiBeige,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                '$totalVotes ${totalVotes == 1 ? 'vote' : 'votes'}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            poll.question,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            selectedIndex != null
                ? 'You voted · Tap another option to switch your vote'
                : 'Tap an option below to cast your vote',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < poll.options.length; i++) ...[
            PollOptionTile(
              label: poll.options[i],
              percentage: poll.percentageForOption(i),
              votes: poll.votesForOption(i),
              selected: selectedIndex == i,
              showResults: selectedIndex != null || totalVotes > 0,
              onTap: () => onVote(i),
            ),
            if (i < poll.options.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
