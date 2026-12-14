import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/profile_drawer_button.dart';
import '../cubit/ai_chat_cubit.dart';

class AiHeader extends StatelessWidget {
  const AiHeader({
    super.key,
    required this.isSignedIn,
    required this.showDrawerButton,
    required this.watchlistCount,
    required this.onOpenCinemaDna,
    required this.onClear,
  });

  final bool isSignedIn;
  final bool showDrawerButton;
  final int watchlistCount;
  final VoidCallback onOpenCinemaDna;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final hasMessages = context.select<AiChatCubit, bool>(
      (c) => c.state.messages.isNotEmpty,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
      child: Row(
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
                  '${AppConstants.appName} AI',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  isSignedIn
                      ? '$watchlistCount ${watchlistCount == 1 ? 'movie' : 'movies'} in your watchlist context'
                      : 'Ask for movie night picks & recommendations',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: onOpenCinemaDna,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.khakiBeige,
              backgroundColor: AppColors.khakiBeige.withValues(alpha: 0.1),
              side: BorderSide(
                color: AppColors.khakiBeige.withValues(alpha: 0.45),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.fingerprint_rounded, size: 16),
            label: const Text(
              'DNA',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          if (hasMessages)
            IconButton(
              onPressed: onClear,
              tooltip: 'New chat',
              icon: const Icon(
                Icons.refresh_rounded,
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}
