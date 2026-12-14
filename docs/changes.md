# CineList refactor summary

[Walkthrough](walkthrough.md) · [File inventory](changed-files.md) · [Screenshot gallery](screenshots.md)

The review covered **17 screen files**. Sixteen changed. Email verification already followed the single-screen structure. The refactor kept BLoC, Cubit and GoRouter. Screens still own their route, lifecycle and layout. Feature widgets, sheets and dialogs now have separate files.

## Where the code moved

Across the screen files, the line count went from **12,737 to 5,152**. This measures how much code remains in screens. Most extracted UI still exists in the project. Counts include formatting and compare the working tree with `7448a8b`.

| Screen | Before | After | Main change |
| --- | ---: | ---: | --- |
| [splash_screen.dart](../lib/core/widgets/splash_screen.dart) | 344 | 266 | Moved the orbit painter and animated loading bar into core widgets. |
| [admin_screen.dart](../lib/features/admin/presentation/screens/admin_screen.dart) | 1,016 | 41 | Moved the staff panel and report, review, user and poll tabs into separate widgets. |
| [ai_chat_screen.dart](../lib/features/ai_chat/presentation/screens/ai_chat_screen.dart) | 1,191 | 328 | Separated mood choices, image selection, prompt list, message bubbles and composer. |
| [auth_screen.dart](../lib/features/auth/presentation/screens/auth_screen.dart) | 540 | 462 | Extracted the password reset dialog. |
| [verify_email_screen.dart](../lib/features/auth/presentation/screens/verify_email_screen.dart) | 192 | 192 | Already had one screen widget. Checked and left unchanged. |
| [community_polls_screen.dart](../lib/features/community/presentation/screens/community_polls_screen.dart) | 350 | 131 | Extracted poll cards and options and added a retryable stream. |
| [community_screen.dart](../lib/features/community/presentation/screens/community_screen.dart) | 1,795 | 496 | Separated search, tabs, rankings, list views, challenge banner and review cards. |
| [following_feed_screen.dart](../lib/features/community/presentation/screens/following_feed_screen.dart) | 700 | 418 | Shared the review card and extracted list tiles and overlap calculations. |
| [notifications_screen.dart](../lib/features/community/presentation/screens/notifications_screen.dart) | 337 | 89 | Extracted notification tiles and badges. Explained the pause in the empty view. |
| [rate_review_screen.dart](../lib/features/community/presentation/screens/rate_review_screen.dart) | 597 | 361 | Extracted title header, star picker and switches. Kept failed drafts editable. |
| [discover_screen.dart](../lib/features/discover/presentation/screens/discover_screen.dart) | 1,079 | 371 | Extracted search header, genre sheet, anime controls, scrolling content and save-aware cards. |
| [web_landing_screen.dart](../lib/features/landing/presentation/screens/web_landing_screen.dart) | 636 | 271 | Separated the top bar, introduction, showcase and feature cards. |
| [movie_details_screen.dart](../lib/features/movie_details/presentation/screens/movie_details_screen.dart) | 1,211 | 39 | Separated loading, loaded content, personal notes, review sorting and community sections. |
| [profile_screen.dart](../lib/features/profile/presentation/screens/profile_screen.dart) | 655 | 517 | Extracted statistics and reputation cards. |
| [public_user_profile_screen.dart](../lib/features/profile/presentation/screens/public_user_profile_screen.dart) | 708 | 471 | Separated role and statistic labels, public lists and reviews. Added load recovery. |
| [cinema_stats_screen.dart](../lib/features/watchlist/presentation/screens/cinema_stats_screen.dart) | 519 | 331 | Moved summary calculations into a model and extracted statistic cards. |
| [watchlist_screen.dart](../lib/features/watchlist/presentation/screens/watchlist_screen.dart) | 867 | 368 | Extracted list and grid content, collection controls and publishing dialog. |

## Behavior and data

- **Movie and TV identity.** The [shared identity](../lib/shared/models/movie_summary.dart) combines media type and TMDB ID. A film and a series with ID 42 use separate document keys, `42` and `tv_42`. Collection references preserve this distinction. [Collection synchronization](../lib/features/community/presentation/collection_sync.dart) compares public snapshot contents and skips unchanged lists.
- **Chat privacy.** The [AI Cubit](../lib/features/ai_chat/presentation/cubit/ai_chat_cubit.dart) cancels old streams on account changes. [Preferences](../lib/core/storage/preferences_service.dart) store history under each UID. Guest messages stay in memory. The app ignores older history with no owner.
- **Review publishing.** Watchlist and details use the [same composer flow](../lib/features/community/presentation/open_rate_review.dart). It waits for the private save before requesting a public post. The two writes can still succeed or fail independently. Edits preserve existing engagement.
- **Community permissions.** The [rules](../firestore.rules) restrict review edits, reactions, report content and challenge participation. Reputation is frozen and new client-created notifications are disabled. Cards request comment counts and the reply sheet streams the comments. The app ignores untrusted verification flags.
- **Accessibility and error handling.** The app respects system text scaling. The rating controls adapt to narrow widths. A [shared stream builder](../lib/core/widgets/retryable_stream_builder.dart) offers retry actions on failed reads.
- **Dependencies.** Dart 3.13.7 resolves `bloc` 9.2.2, `flutter_bloc` 9.1.2 and `bloc_test` 10.0.1. The newer patches from the IDE require Dart 3.14 or later.

## Evidence and remaining issues

Static analysis reported no issues. The implementation passed **88 Flutter tests** and **6 Firestore Emulator scenarios**. The review composer was tested at 320, 360, 390, 768, 1024 and 1440 logical pixels with enlarged text and a simulated keyboard.

The live guest run exposed two issues worth retesting. The [genre sheet](screenshots.md#discover-and-filters) overlaps the navigation bar. The [polls request](screenshots.md#community-and-failed-requests) failed even after retry. Its cause remains unconfirmed.

**Release warning.** The Firestore rules have not been deployed. Provider credentials are still bundled with the application. See the [rollout audit](refactor-audit.md) and [server-side credential plan](credential-protection.md) before distributing builds.
