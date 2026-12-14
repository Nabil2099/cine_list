import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class LandingTopBar extends StatelessWidget {
  const LandingTopBar({
    super.key,
    required this.onSignIn,
    required this.onGetStarted,
    this.onBrowseAsGuest,
  });

  final VoidCallback onSignIn;
  final VoidCallback onGetStarted;
  final VoidCallback? onBrowseAsGuest;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 640;

    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(
            'assets/images/app_icon.png',
            width: 38,
            height: 38,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'CineList',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
        ),
        if (isWide && onBrowseAsGuest != null) ...[
          TextButton(
            onPressed: onBrowseAsGuest,
            child: const Text('Explore as Guest'),
          ),
          const SizedBox(width: 4),
        ],
        TextButton(onPressed: onSignIn, child: const Text('Sign In')),
        if (isWide) ...[
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onGetStarted,
            child: const Text('Get Started'),
          ),
        ],
      ],
    );
  }
}
