import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/feature_card.dart';
import '../widgets/hero_copy.dart';
import '../widgets/hero_showcase_card.dart';
import '../widgets/landing_top_bar.dart';

/// Web-only landing page showcasing everything CineList provides before login.
class WebLandingScreen extends StatelessWidget {
  const WebLandingScreen({
    super.key,
    required this.onSignIn,
    required this.onGetStarted,
    this.onBrowseAsGuest,
  });

  final VoidCallback onSignIn;
  final VoidCallback onGetStarted;
  final VoidCallback? onBrowseAsGuest;

  static const _features = [
    (
      icon: Icons.explore_rounded,
      color: AppColors.pacificBlue,
      title: 'Smart Discovery',
      description: 'Browse Trending, Now Playing, Upcoming, Popular, and Top Rated films with instant genre filtering and quick-save.',
    ),
    (
      icon: Icons.bookmark_added_rounded,
      color: AppColors.khakiBeige,
      title: 'Watchlist & Collections',
      description: 'Organize Want to Watch and Watched titles, create custom themed lists, rate 1–5★, and spin Tonight\'s Pick.',
    ),
    (
      icon: Icons.auto_awesome_rounded,
      color: AppColors.softPeriwinkle,
      title: 'CineList AI Concierge',
      description: 'Get personalized Gemini recommendations tailored to your watchlist and ratings—or pick a 1-tap mood.',
    ),
    (
      icon: Icons.play_circle_fill_rounded,
      color: AppColors.pacificBlue,
      title: 'Trailers & Where to Watch',
      description: 'Watch official trailers, check streaming/rent/buy providers, and tap any cast member for their full filmography.',
    ),
    (
      icon: Icons.groups_rounded,
      color: AppColors.khakiBeige,
      title: 'Community & Reviews',
      description: 'Customize your avatar and bio, publish star-rated movie reviews, upvote helpful takes, and share picks.',
    ),
    (
      icon: Icons.sync_rounded,
      color: AppColors.softPeriwinkle,
      title: 'Real-Time Cloud Sync',
      description: 'Your watchlist, custom collections, ratings, and profile stay synced across Web and Android in real time.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 920;

    return Scaffold(
      backgroundColor: AppColors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Cinematic ambient background glow
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.7),
                radius: 1.15,
                colors: [
                  AppColors.pacificBlue.withValues(alpha: 0.16),
                  AppColors.softPeriwinkle.withValues(alpha: 0.08),
                  AppColors.surfaceBase,
                  AppColors.black,
                ],
                stops: const [0.0, 0.35, 0.72, 1.0],
              ),
            ),
          ),
          SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 22,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Top navigation bar
                      LandingTopBar(
                        onSignIn: onSignIn,
                        onGetStarted: onGetStarted,
                        onBrowseAsGuest: onBrowseAsGuest,
                      ),
                      SizedBox(height: isWide ? 64 : 40),

                      // Hero section
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 6,
                              child: HeroCopy(
                                onSignIn: onSignIn,
                                onGetStarted: onGetStarted,
                                onBrowseAsGuest: onBrowseAsGuest,
                              ),
                            ),
                            const SizedBox(width: 40),
                            const Expanded(flex: 5, child: HeroShowcaseCard()),
                          ],
                        )
                      else ...[
                        HeroCopy(
                          onSignIn: onSignIn,
                          onGetStarted: onGetStarted,
                          onBrowseAsGuest: onBrowseAsGuest,
                        ),
                        const SizedBox(height: 32),
                        const HeroShowcaseCard(),
                      ],

                      SizedBox(height: isWide ? 76 : 52),

                      // Features section header
                      const Text(
                        'EVERYTHING YOU NEED FOR MOVIE NIGHT',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.khakiBeige,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'What CineList Provides',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 28),

                      // Features Grid
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 900
                              ? 3
                              : constraints.maxWidth >= 580
                              ? 2
                              : 1;
                          const spacing = 18.0;
                          final itemWidth =
                              (constraints.maxWidth - (spacing * (cols - 1))) /
                              cols;

                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: _features
                                .map(
                                  (f) => SizedBox(
                                    width: itemWidth,
                                    child: FeatureCard(
                                      icon: f.icon,
                                      accentColor: f.color,
                                      title: f.title,
                                      description: f.description,
                                    ),
                                  ),
                                )
                                .toList(),
                          );
                        },
                      ),

                      const SizedBox(height: 56),

                      // Bottom CTA Banner
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 34,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.pacificBlue.withValues(alpha: 0.18),
                              AppColors.surfaceCard,
                              AppColors.softPeriwinkle.withValues(alpha: 0.14),
                            ],
                          ),
                          border: Border.all(color: AppColors.surfaceBorder),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Ready to build your watchlist?',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Sign in or create a free account to sync your movies, AI picks, and community reviews.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14.5,
                              ),
                            ),
                            const SizedBox(height: 22),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              alignment: WrapAlignment.center,
                              children: [
                                FilledButton.icon(
                                  onPressed: onGetStarted,
                                  icon: const Icon(Icons.rocket_launch_rounded),
                                  label: const Text('Get Started Free'),
                                ),
                                OutlinedButton(
                                  onPressed: onSignIn,
                                  child: const Text('Sign In'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 34),
                      const Text(
                        'CineList  ·  Discover. Save. Watch.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
