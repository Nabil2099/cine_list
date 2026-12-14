import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'community_subview.dart';
import 'subview_tab_button.dart';

class CommunitySubviewSwitcher extends StatelessWidget {
  const CommunitySubviewSwitcher({
    super.key,
    required this.selected,
    required this.listsCount,
    required this.leaderboardCount,
    required this.onSelect,
  });

  final CommunitySubview selected;
  final int listsCount;
  final int leaderboardCount;
  final ValueChanged<CommunitySubview> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: SubviewTabButton(
              icon: Icons.rate_review_outlined,
              label: 'Reviews',
              selected: selected == CommunitySubview.reviews,
              onTap: () => onSelect(CommunitySubview.reviews),
            ),
          ),
          Expanded(
            child: SubviewTabButton(
              icon: Icons.collections_bookmark_outlined,
              label: listsCount > 0 ? 'Lists ($listsCount)' : 'Lists',
              selected: selected == CommunitySubview.lists,
              onTap: () => onSelect(CommunitySubview.lists),
            ),
          ),
          Expanded(
            child: SubviewTabButton(
              icon: Icons.leaderboard_rounded,
              label: leaderboardCount > 0
                  ? 'Ranks ($leaderboardCount)'
                  : 'Ranks',
              selected: selected == CommunitySubview.leaderboard,
              onTap: () => onSelect(CommunitySubview.leaderboard),
            ),
          ),
        ],
      ),
    );
  }
}
