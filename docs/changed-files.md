# Changed files

[Walkthrough](walkthrough.md) · [Change summary](changes.md) · [Live screenshots](screenshots.md)

Compared with Git commit `7448a8b`, the implementation touched **131 files** before this documentation pass. There were 46 modified files and 85 new files. The tables link to the working tree. Counts include formatting. For new files, additions equal the full file length.

The documentation pass also updated [README.md](../README.md) and added [this inventory](changed-files.md), the [walkthrough](walkthrough.md), [change summary](changes.md), [gallery](screenshots.md) and the [PNG captures](screenshots/). They are excluded from the implementation totals.

## Project configuration and audit (7)

| File | Status | Added | Removed | Responsibility |
| --- | --- | ---: | ---: | --- |
| [.gitignore](../.gitignore) | Modified | 4 | 0 | Emulator logs and local Node dependencies |
| [README.md](../README.md) | Modified | 13 | 6 | Setup, verification and release guidance |
| [docs/credential-protection.md](../docs/credential-protection.md) | Added | 15 | 0 | Future server-side migration |
| [docs/refactor-audit.md](../docs/refactor-audit.md) | Added | 28 | 0 | Findings, compatibility and rollout |
| [firestore.rules](../firestore.rules) | Modified | 88 | 44 | Ownership, membership, moderation and data validation |
| [pubspec.lock](../pubspec.lock) | Modified | 6 | 6 | Resolved versions and checksums |
| [pubspec.yaml](../pubspec.yaml) | Modified | 2 | 2 | Bloc dependency constraints |

## App shell and shared UI (11)

| File | Status | Added | Removed | Responsibility |
| --- | --- | ---: | ---: | --- |
| [lib/app.dart](../lib/app.dart) | Modified | 10 | 51 | Account binding, text scaling and list synchronization |
| [lib/core/routing/app_router.dart](../lib/core/routing/app_router.dart) | Modified | 7 | 1 | Reset chat screen on account change |
| [lib/core/storage/preferences_service.dart](../lib/core/storage/preferences_service.dart) | Modified | 7 | 4 | `PreferencesService` |
| [lib/core/widgets/animated_shimmer_bar.dart](../lib/core/widgets/animated_shimmer_bar.dart) | Added | 42 | 0 | `AnimatedShimmerBar` |
| [lib/core/widgets/orbit_ring_painter.dart](../lib/core/widgets/orbit_ring_painter.dart) | Added | 46 | 0 | `OrbitRingPainter` |
| [lib/core/widgets/retryable_stream_builder.dart](../lib/core/widgets/retryable_stream_builder.dart) | Added | 46 | 0 | `RetryableStreamBuilder` |
| [lib/core/widgets/splash_screen.dart](../lib/core/widgets/splash_screen.dart) | Modified | 4 | 82 | `AnimatedSplashScreen` |
| [lib/shared/models/movie_summary.dart](../lib/shared/models/movie_summary.dart) | Modified | 14 | 0 | Shared media identity and document keys |
| [lib/shared/widgets/movie_poster.dart](../lib/shared/widgets/movie_poster.dart) | Modified | 5 | 55 | `MoviePoster` |
| [lib/shared/widgets/poster_fallback.dart](../lib/shared/widgets/poster_fallback.dart) | Added | 24 | 0 | `PosterFallback` |
| [lib/shared/widgets/poster_placeholder.dart](../lib/shared/widgets/poster_placeholder.dart) | Added | 26 | 0 | `PosterPlaceholder` |

## Landing (6)

| File | Status | Added | Removed | Responsibility |
| --- | --- | ---: | ---: | --- |
| [lib/features/landing/presentation/screens/web_landing_screen.dart](../lib/features/landing/presentation/screens/web_landing_screen.dart) | Modified | 10 | 375 | `WebLandingScreen` |
| [lib/features/landing/presentation/widgets/feature_card.dart](../lib/features/landing/presentation/widgets/feature_card.dart) | Added | 62 | 0 | `FeatureCard` |
| [lib/features/landing/presentation/widgets/hero_copy.dart](../lib/features/landing/presentation/widgets/hero_copy.dart) | Added | 102 | 0 | `HeroCopy` |
| [lib/features/landing/presentation/widgets/hero_showcase_card.dart](../lib/features/landing/presentation/widgets/hero_showcase_card.dart) | Added | 94 | 0 | `HeroShowcaseCard` |
| [lib/features/landing/presentation/widgets/landing_top_bar.dart](../lib/features/landing/presentation/widgets/landing_top_bar.dart) | Added | 64 | 0 | `LandingTopBar` |
| [lib/features/landing/presentation/widgets/showcase_row.dart](../lib/features/landing/presentation/widgets/showcase_row.dart) | Added | 67 | 0 | `ShowcaseRow` |

## Authentication (2)

| File | Status | Added | Removed | Responsibility |
| --- | --- | ---: | ---: | --- |
| [lib/features/auth/presentation/screens/auth_screen.dart](../lib/features/auth/presentation/screens/auth_screen.dart) | Modified | 4 | 82 | `AuthScreen` |
| [lib/features/auth/presentation/widgets/forgot_password_dialog.dart](../lib/features/auth/presentation/widgets/forgot_password_dialog.dart) | Added | 84 | 0 | `ForgotPasswordDialog` |

## Discover (8)

| File | Status | Added | Removed | Responsibility |
| --- | --- | ---: | ---: | --- |
| [lib/features/discover/presentation/screens/discover_screen.dart](../lib/features/discover/presentation/screens/discover_screen.dart) | Modified | 193 | 901 | `DiscoverScreen` |
| [lib/features/discover/presentation/widgets/anime_media_filter_bar.dart](../lib/features/discover/presentation/widgets/anime_media_filter_bar.dart) | Added | 57 | 0 | `AnimeMediaFilterBar` |
| [lib/features/discover/presentation/widgets/discover_header.dart](../lib/features/discover/presentation/widgets/discover_header.dart) | Added | 127 | 0 | `DiscoverHeader` |
| [lib/features/discover/presentation/widgets/discover_loaded_slivers.dart](../lib/features/discover/presentation/widgets/discover_loaded_slivers.dart) | Added | 265 | 0 | `DiscoverLoadedSlivers` |
| [lib/features/discover/presentation/widgets/genre_filter_sheet.dart](../lib/features/discover/presentation/widgets/genre_filter_sheet.dart) | Added | 124 | 0 | Modal genre selector |
| [lib/features/discover/presentation/widgets/genre_sheet_chip.dart](../lib/features/discover/presentation/widgets/genre_sheet_chip.dart) | Added | 43 | 0 | `GenreSheetChip` |
| [lib/features/discover/presentation/widgets/genre_sort_button.dart](../lib/features/discover/presentation/widgets/genre_sort_button.dart) | Added | 73 | 0 | `GenreSortButton` |
| [lib/features/discover/presentation/widgets/watchlist_aware_movie_card.dart](../lib/features/discover/presentation/widgets/watchlist_aware_movie_card.dart) | Added | 72 | 0 | `WatchlistAwareMovieCard` |

## Movie details (10)

| File | Status | Added | Removed | Responsibility |
| --- | --- | ---: | ---: | --- |
| [lib/features/movie_details/data/models/movie_details_model.dart](../lib/features/movie_details/data/models/movie_details_model.dart) | Modified | 2 | 0 | `MovieDetailsModel` |
| [lib/features/movie_details/presentation/screens/movie_details_screen.dart](../lib/features/movie_details/presentation/screens/movie_details_screen.dart) | Modified | 2 | 1174 | `MovieDetailsScreen` |
| [lib/features/movie_details/presentation/widgets/circle_icon_button.dart](../lib/features/movie_details/presentation/widgets/circle_icon_button.dart) | Added | 41 | 0 | `CircleIconButton` |
| [lib/features/movie_details/presentation/widgets/community_consensus_card.dart](../lib/features/movie_details/presentation/widgets/community_consensus_card.dart) | Added | 153 | 0 | `CommunityConsensusCard` |
| [lib/features/movie_details/presentation/widgets/details_content.dart](../lib/features/movie_details/presentation/widgets/details_content.dart) | Added | 286 | 0 | `DetailsContent` |
| [lib/features/movie_details/presentation/widgets/loaded_body.dart](../lib/features/movie_details/presentation/widgets/loaded_body.dart) | Added | 99 | 0 | `LoadedBody` |
| [lib/features/movie_details/presentation/widgets/movie_community_reviews_section.dart](../lib/features/movie_details/presentation/widgets/movie_community_reviews_section.dart) | Added | 295 | 0 | `MovieCommunityReviewsSection` |
| [lib/features/movie_details/presentation/widgets/movie_details_view.dart](../lib/features/movie_details/presentation/widgets/movie_details_view.dart) | Added | 181 | 0 | `MovieDetailsView` |
| [lib/features/movie_details/presentation/widgets/personal_review_card.dart](../lib/features/movie_details/presentation/widgets/personal_review_card.dart) | Added | 74 | 0 | `PersonalReviewCard` |
| [lib/features/movie_details/presentation/widgets/review_sort_pill.dart](../lib/features/movie_details/presentation/widgets/review_sort_pill.dart) | Added | 45 | 0 | `ReviewSortPill` |

## Watchlist (14)

| File | Status | Added | Removed | Responsibility |
| --- | --- | ---: | ---: | --- |
| [lib/features/watchlist/data/models/cinema_stats_summary.dart](../lib/features/watchlist/data/models/cinema_stats_summary.dart) | Added | 128 | 0 | `MonthlyWatchCount`, `CinemaStatsSummary` |
| [lib/features/watchlist/data/models/watchlist_movie_model.dart](../lib/features/watchlist/data/models/watchlist_movie_model.dart) | Modified | 4 | 0 | `WatchlistFilterStatus`, `WatchlistMovieModel` |
| [lib/features/watchlist/data/repositories/watchlist_repository.dart](../lib/features/watchlist/data/repositories/watchlist_repository.dart) | Modified | 72 | 17 | `WatchlistRepository` |
| [lib/features/watchlist/presentation/cubit/watchlist_cubit.dart](../lib/features/watchlist/presentation/cubit/watchlist_cubit.dart) | Modified | 62 | 41 | `WatchlistCubit` |
| [lib/features/watchlist/presentation/cubit/watchlist_state.dart](../lib/features/watchlist/presentation/cubit/watchlist_state.dart) | Modified | 2 | 2 | `WatchlistLoadStatus`, `WatchlistSortOption`, `WatchlistState` |
| [lib/features/watchlist/presentation/screens/cinema_stats_screen.dart](../lib/features/watchlist/presentation/screens/cinema_stats_screen.dart) | Modified | 13 | 201 | `CinemaStatsScreen` |
| [lib/features/watchlist/presentation/screens/watchlist_screen.dart](../lib/features/watchlist/presentation/screens/watchlist_screen.dart) | Modified | 238 | 737 | `WatchlistScreen` |
| [lib/features/watchlist/presentation/widgets/collection_chip.dart](../lib/features/watchlist/presentation/widgets/collection_chip.dart) | Added | 40 | 0 | `CollectionChip` |
| [lib/features/watchlist/presentation/widgets/collection_picker_sheet.dart](../lib/features/watchlist/presentation/widgets/collection_picker_sheet.dart) | Modified | 1 | 1 | `CreateCollectionDialog`, `CollectionPickerSheet` |
| [lib/features/watchlist/presentation/widgets/collections_bar.dart](../lib/features/watchlist/presentation/widgets/collections_bar.dart) | Added | 159 | 0 | `CollectionsBar` |
| [lib/features/watchlist/presentation/widgets/hero_stat.dart](../lib/features/watchlist/presentation/widgets/hero_stat.dart) | Added | 39 | 0 | `HeroStat` |
| [lib/features/watchlist/presentation/widgets/publish_curated_list_dialog.dart](../lib/features/watchlist/presentation/widgets/publish_curated_list_dialog.dart) | Added | 76 | 0 | `PublishCuratedListDialog` |
| [lib/features/watchlist/presentation/widgets/section_card.dart](../lib/features/watchlist/presentation/widgets/section_card.dart) | Added | 37 | 0 | `SectionCard` |
| [lib/features/watchlist/presentation/widgets/watchlist_body_sliver.dart](../lib/features/watchlist/presentation/widgets/watchlist_body_sliver.dart) | Added | 233 | 0 | `WatchlistBodySliver` |

## Community (37)

| File | Status | Added | Removed | Responsibility |
| --- | --- | ---: | ---: | --- |
| [lib/features/community/data/models/community_movie_spotlight.dart](../lib/features/community/data/models/community_movie_spotlight.dart) | Modified | 5 | 0 | `CommunityMovieSpotlight` |
| [lib/features/community/data/models/curated_list_model.dart](../lib/features/community/data/models/curated_list_model.dart) | Modified | 19 | 3 | `CuratedListMovie`, `CuratedListModel` |
| [lib/features/community/data/models/movie_review_model.dart](../lib/features/community/data/models/movie_review_model.dart) | Modified | 8 | 3 | `MovieReviewModel` |
| [lib/features/community/data/repositories/community_repository.dart](../lib/features/community/data/repositories/community_repository.dart) | Modified | 68 | 98 | `CommunityRepository` |
| [lib/features/community/presentation/bloc/community_bloc.dart](../lib/features/community/presentation/bloc/community_bloc.dart) | Modified | 40 | 104 | `CommunityBloc` |
| [lib/features/community/presentation/collection_sync.dart](../lib/features/community/presentation/collection_sync.dart) | Added | 36 | 0 | Detect changes to public collection snapshots |
| [lib/features/community/presentation/cubit/community_state.dart](../lib/features/community/presentation/cubit/community_state.dart) | Modified | 11 | 10 | `CommunityStatus`, `CommunitySortOption`, `CommunityState` |
| [lib/features/community/presentation/following_feed.dart](../lib/features/community/presentation/following_feed.dart) | Added | 86 | 0 | Feed entries and overlap calculations |
| [lib/features/community/presentation/open_rate_review.dart](../lib/features/community/presentation/open_rate_review.dart) | Added | 74 | 0 | One review flow for watchlist and movie details |
| [lib/features/community/presentation/screens/community_polls_screen.dart](../lib/features/community/presentation/screens/community_polls_screen.dart) | Modified | 8 | 227 | `CommunityPollsScreen` |
| [lib/features/community/presentation/screens/community_screen.dart](../lib/features/community/presentation/screens/community_screen.dart) | Modified | 380 | 1679 | `CommunityScreen` |
| [lib/features/community/presentation/screens/following_feed_screen.dart](../lib/features/community/presentation/screens/following_feed_screen.dart) | Modified | 281 | 563 | `FollowingFeedScreen` |
| [lib/features/community/presentation/screens/notifications_screen.dart](../lib/features/community/presentation/screens/notifications_screen.dart) | Modified | 7 | 255 | `NotificationsScreen` |
| [lib/features/community/presentation/screens/rate_review_screen.dart](../lib/features/community/presentation/screens/rate_review_screen.dart) | Modified | 177 | 413 | `RateReviewScreen` |
| [lib/features/community/presentation/unified_review_result.dart](../lib/features/community/presentation/unified_review_result.dart) | Added | 13 | 0 | `UnifiedReviewResult` |
| [lib/features/community/presentation/widgets/community_review_card.dart](../lib/features/community/presentation/widgets/community_review_card.dart) | Modified | 364 | 366 | `CommunityReviewCard` |
| [lib/features/community/presentation/widgets/community_search_bar.dart](../lib/features/community/presentation/widgets/community_search_bar.dart) | Added | 76 | 0 | `CommunitySearchBar` |
| [lib/features/community/presentation/widgets/community_subview.dart](../lib/features/community/presentation/widgets/community_subview.dart) | Added | 1 | 0 | `CommunitySubview` |
| [lib/features/community/presentation/widgets/community_subview_switcher.dart](../lib/features/community/presentation/widgets/community_subview_switcher.dart) | Added | 62 | 0 | `CommunitySubviewSwitcher` |
| [lib/features/community/presentation/widgets/curated_lists_sliver.dart](../lib/features/community/presentation/widgets/curated_lists_sliver.dart) | Added | 271 | 0 | `CuratedListsSliver` |
| [lib/features/community/presentation/widgets/featured_reviews_strip.dart](../lib/features/community/presentation/widgets/featured_reviews_strip.dart) | Added | 196 | 0 | `FeaturedReviewsStrip` |
| [lib/features/community/presentation/widgets/feed_review_card.dart](../lib/features/community/presentation/widgets/feed_review_card.dart) | Added | 142 | 0 | `FeedReviewCard` |
| [lib/features/community/presentation/widgets/followed_list_card.dart](../lib/features/community/presentation/widgets/followed_list_card.dart) | Added | 121 | 0 | `FollowedListCard` |
| [lib/features/community/presentation/widgets/full_poll_card.dart](../lib/features/community/presentation/widgets/full_poll_card.dart) | Added | 124 | 0 | `FullPollCard` |
| [lib/features/community/presentation/widgets/leaderboard_row.dart](../lib/features/community/presentation/widgets/leaderboard_row.dart) | Added | 215 | 0 | `LeaderboardRow` |
| [lib/features/community/presentation/widgets/leaderboard_sliver.dart](../lib/features/community/presentation/widgets/leaderboard_sliver.dart) | Added | 115 | 0 | `LeaderboardSliver` |
| [lib/features/community/presentation/widgets/notification_tile.dart](../lib/features/community/presentation/widgets/notification_tile.dart) | Added | 224 | 0 | `NotificationTile` |
| [lib/features/community/presentation/widgets/poll_option_tile.dart](../lib/features/community/presentation/widgets/poll_option_tile.dart) | Added | 103 | 0 | `PollOptionTile` |
| [lib/features/community/presentation/widgets/polls_header_button.dart](../lib/features/community/presentation/widgets/polls_header_button.dart) | Added | 59 | 0 | `PollsHeaderButton` |
| [lib/features/community/presentation/widgets/reply_count_label.dart](../lib/features/community/presentation/widgets/reply_count_label.dart) | Added | 44 | 0 | `ReplyCountLabel` |
| [lib/features/community/presentation/widgets/review_movie_header.dart](../lib/features/community/presentation/widgets/review_movie_header.dart) | Added | 73 | 0 | `ReviewMovieHeader` |
| [lib/features/community/presentation/widgets/review_rating_picker.dart](../lib/features/community/presentation/widgets/review_rating_picker.dart) | Added | 78 | 0 | `ReviewRatingPicker` |
| [lib/features/community/presentation/widgets/review_replies_sheet.dart](../lib/features/community/presentation/widgets/review_replies_sheet.dart) | Modified | 9 | 22 | `ReviewRepliesSheet` |
| [lib/features/community/presentation/widgets/subview_tab_button.dart](../lib/features/community/presentation/widgets/subview_tab_button.dart) | Added | 66 | 0 | `SubviewTabButton` |
| [lib/features/community/presentation/widgets/toggle_card.dart](../lib/features/community/presentation/widgets/toggle_card.dart) | Added | 145 | 0 | `ToggleCard` |
| [lib/features/community/presentation/widgets/type_badge.dart](../lib/features/community/presentation/widgets/type_badge.dart) | Added | 34 | 0 | `TypeBadge` |
| [lib/features/community/presentation/widgets/weekly_challenge_banner.dart](../lib/features/community/presentation/widgets/weekly_challenge_banner.dart) | Added | 184 | 0 | `WeeklyChallengeBanner` |

## AI chat (15)

| File | Status | Added | Removed | Responsibility |
| --- | --- | ---: | ---: | --- |
| [lib/features/ai_chat/data/repositories/ai_chat_repository.dart](../lib/features/ai_chat/data/repositories/ai_chat_repository.dart) | Modified | 6 | 14 | `AiChatRepository` |
| [lib/features/ai_chat/presentation/cubit/ai_chat_cubit.dart](../lib/features/ai_chat/presentation/cubit/ai_chat_cubit.dart) | Modified | 47 | 19 | `AiChatCubit` |
| [lib/features/ai_chat/presentation/screens/ai_chat_screen.dart](../lib/features/ai_chat/presentation/screens/ai_chat_screen.dart) | Modified | 96 | 959 | `AiChatScreen` |
| [lib/features/ai_chat/presentation/widgets/ai_empty_prompts.dart](../lib/features/ai_chat/presentation/widgets/ai_empty_prompts.dart) | Added | 185 | 0 | `AiEmptyPrompts` |
| [lib/features/ai_chat/presentation/widgets/ai_header.dart](../lib/features/ai_chat/presentation/widgets/ai_header.dart) | Added | 91 | 0 | `AiHeader` |
| [lib/features/ai_chat/presentation/widgets/ai_pick_cards_row.dart](../lib/features/ai_chat/presentation/widgets/ai_pick_cards_row.dart) | Modified | 2 | 2 | `AiRecommendedPick`, `AiPickCardsRow` |
| [lib/features/ai_chat/presentation/widgets/chat_bubble.dart](../lib/features/ai_chat/presentation/widgets/chat_bubble.dart) | Added | 269 | 0 | `ChatBubble` |
| [lib/features/ai_chat/presentation/widgets/chat_input_bar.dart](../lib/features/ai_chat/presentation/widgets/chat_input_bar.dart) | Added | 106 | 0 | `ChatInputBar` |
| [lib/features/ai_chat/presentation/widgets/cinema_dna_sheet.dart](../lib/features/ai_chat/presentation/widgets/cinema_dna_sheet.dart) | Modified | 4 | 5 | `CinemaDnaSheet` |
| [lib/features/ai_chat/presentation/widgets/follow_up_refinement_bar.dart](../lib/features/ai_chat/presentation/widgets/follow_up_refinement_bar.dart) | Added | 58 | 0 | `FollowUpRefinementBar` |
| [lib/features/ai_chat/presentation/widgets/image_source_sheet.dart](../lib/features/ai_chat/presentation/widgets/image_source_sheet.dart) | Added | 40 | 0 | `ImageSourceSheet` |
| [lib/features/ai_chat/presentation/widgets/mood_option.dart](../lib/features/ai_chat/presentation/widgets/mood_option.dart) | Added | 7 | 0 | `MoodOption` |
| [lib/features/ai_chat/presentation/widgets/mood_picker_bar.dart](../lib/features/ai_chat/presentation/widgets/mood_picker_bar.dart) | Added | 53 | 0 | `MoodPickerBar` |
| [lib/features/ai_chat/presentation/widgets/pending_image_bar.dart](../lib/features/ai_chat/presentation/widgets/pending_image_bar.dart) | Added | 82 | 0 | `PendingImageBar` |
| [lib/features/ai_chat/presentation/widgets/typing_bubble.dart](../lib/features/ai_chat/presentation/widgets/typing_bubble.dart) | Added | 45 | 0 | `TypingBubble` |

## Profile (8)

| File | Status | Added | Removed | Responsibility |
| --- | --- | ---: | ---: | --- |
| [lib/features/profile/presentation/screens/profile_screen.dart](../lib/features/profile/presentation/screens/profile_screen.dart) | Modified | 7 | 145 | `ProfileScreen` |
| [lib/features/profile/presentation/screens/public_user_profile_screen.dart](../lib/features/profile/presentation/screens/public_user_profile_screen.dart) | Modified | 32 | 269 | `PublicUserProfileScreen` |
| [lib/features/profile/presentation/widgets/karma_rank_card.dart](../lib/features/profile/presentation/widgets/karma_rank_card.dart) | Added | 97 | 0 | `KarmaRankCard` |
| [lib/features/profile/presentation/widgets/public_list_card.dart](../lib/features/profile/presentation/widgets/public_list_card.dart) | Added | 90 | 0 | `PublicListCard` |
| [lib/features/profile/presentation/widgets/public_review_tile.dart](../lib/features/profile/presentation/widgets/public_review_tile.dart) | Added | 90 | 0 | `PublicReviewTile` |
| [lib/features/profile/presentation/widgets/role_pill.dart](../lib/features/profile/presentation/widgets/role_pill.dart) | Added | 46 | 0 | `RolePill` |
| [lib/features/profile/presentation/widgets/stat_box.dart](../lib/features/profile/presentation/widgets/stat_box.dart) | Added | 51 | 0 | `StatBox` |
| [lib/features/profile/presentation/widgets/stat_tile.dart](../lib/features/profile/presentation/widgets/stat_tile.dart) | Added | 49 | 0 | `StatTile` |

## Admin (6)

| File | Status | Added | Removed | Responsibility |
| --- | --- | ---: | ---: | --- |
| [lib/features/admin/presentation/screens/admin_screen.dart](../lib/features/admin/presentation/screens/admin_screen.dart) | Modified | 2 | 977 | `AdminScreen` |
| [lib/features/admin/presentation/widgets/all_reviews_tab.dart](../lib/features/admin/presentation/widgets/all_reviews_tab.dart) | Added | 87 | 0 | `AllReviewsTab` |
| [lib/features/admin/presentation/widgets/polls_tab.dart](../lib/features/admin/presentation/widgets/polls_tab.dart) | Added | 406 | 0 | `PollsTab` |
| [lib/features/admin/presentation/widgets/reports_tab.dart](../lib/features/admin/presentation/widgets/reports_tab.dart) | Added | 180 | 0 | `ReportsTab` |
| [lib/features/admin/presentation/widgets/staff_panel_view.dart](../lib/features/admin/presentation/widgets/staff_panel_view.dart) | Added | 191 | 0 | `StaffPanelView` |
| [lib/features/admin/presentation/widgets/users_tab.dart](../lib/features/admin/presentation/widgets/users_tab.dart) | Added | 160 | 0 | `UsersTab` |

## Tests and emulator setup (6)

| File | Status | Added | Removed | Responsibility |
| --- | --- | ---: | ---: | --- |
| [test/ai_chat_cubit_test.dart](../test/ai_chat_cubit_test.dart) | Modified | 72 | 34 | Scoped history, guest sessions and stream cancellation |
| [test/community_bloc_test.dart](../test/community_bloc_test.dart) | Modified | 94 | 111 | TV identity, spoilers and frozen reputation |
| [test/firestore/package-lock.json](../test/firestore/package-lock.json) | Added | 1835 | 0 | Reproducible emulator test dependencies |
| [test/firestore/package.json](../test/firestore/package.json) | Added | 1 | 0 | Node test script and Firebase test dependencies |
| [test/firestore/rules.test.mjs](../test/firestore/rules.test.mjs) | Added | 102 | 0 | Six authorization scenarios |
| [test/refactor_test.dart](../test/refactor_test.dart) | Added | 187 | 0 | Structure, media identity, sync, retry, draft and layout tests |

## Linux preview (1)

| File | Status | Added | Removed | Responsibility |
| --- | --- | ---: | ---: | --- |
| [tool/linux_preview.dart](../tool/linux_preview.dart) | Added | 113 | 0 | Offline Device Preview gallery |
