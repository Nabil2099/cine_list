// Run with flutter run -d linux -t tool/linux_preview.dart.
// The gallery skips Firebase startup and performs no network requests.
import 'package:cine_list/core/theme/app_theme.dart';
import 'package:cine_list/core/widgets/splash_screen.dart';
import 'package:cine_list/features/community/presentation/screens/rate_review_screen.dart';
import 'package:cine_list/features/landing/presentation/screens/web_landing_screen.dart';
import 'package:cine_list/shared/models/movie_summary.dart';
import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(
    DevicePreview(
      storage: DevicePreviewStorage.none(),
      availableLocales: const [Locale('en')],
      builder: (context) => const _PreviewApp(),
    ),
  );
}

class _PreviewApp extends StatelessWidget {
  const _PreviewApp();

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'CineList offline preview',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.darkTheme,
    locale: DevicePreview.locale(context),
    builder: DevicePreview.appBuilder,
    home: const _Gallery(),
  );
}

class _Gallery extends StatelessWidget {
  const _Gallery();

  @override
  Widget build(BuildContext context) {
    const movie = MovieSummary(
      id: 42,
      title: 'A Long Journey Through the City After Midnight',
      releaseDate: '2026-01-01',
      voteAverage: 8.4,
    );
    Future<void> review(bool publish) async {
      final result = await RateReviewScreen.open(
        context,
        movie: movie,
        initialPublishToCommunity: publish,
      );
      if (context.mounted && result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Preview only. No changes were saved.')),
        );
      }
    }

    void landing() {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => WebLandingScreen(
            onSignIn: () => Navigator.pop(context),
            onGetStarted: () => Navigator.pop(context),
            onBrowseAsGuest: () => Navigator.pop(context),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('CineList preview')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Community review'),
            onTap: () => review(true),
          ),
          ListTile(
            title: const Text('Personal note'),
            onTap: () => review(false),
          ),
          ListTile(
            title: const Text('Welcome page'),
            subtitle: const Text('Use any welcome action to return.'),
            onTap: landing,
          ),
          ListTile(
            title: const Text('Splash screen'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => Scaffold(
                  body: SizedBox.expand(
                    child: Stack(
                      children: [
                        const AnimatedSplashScreen(),
                        SafeArea(
                          child: BackButton(
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ],
                    ),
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
