import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/community_poll_model.dart';

class PollsHeaderButton extends StatelessWidget {
  const PollsHeaderButton({
    super.key,
    required this.pinnedPoll,
    required this.currentUid,
    required this.onTap,
  });

  final CommunityPollModel? pinnedPoll;
  final String? currentUid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasUnvotedPoll =
        pinnedPoll != null && pinnedPoll!.selectedOptionFor(currentUid) == null;

    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.pacificBlue,
        backgroundColor: AppColors.pacificBlue.withValues(alpha: 0.1),
        side: BorderSide(color: AppColors.pacificBlue.withValues(alpha: 0.45)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.poll_rounded, size: 17),
          if (hasUnvotedPoll)
            Positioned(
              right: -3,
              top: -3,
              child: Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: AppColors.khakiBeige,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
      label: const Text(
        'Polls',
        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}
