import 'dart:async';
import 'dart:io';

import 'package:cine_list/core/theme/app_theme.dart';
import 'package:cine_list/core/widgets/retryable_stream_builder.dart';
import 'package:cine_list/features/community/data/models/curated_list_model.dart';
import 'package:cine_list/features/community/data/models/movie_review_model.dart';
import 'package:cine_list/features/community/presentation/collection_sync.dart';
import 'package:cine_list/features/community/presentation/screens/rate_review_screen.dart';
import 'package:cine_list/features/community/presentation/widgets/toggle_card.dart';
import 'package:cine_list/features/watchlist/data/models/watchlist_collection_model.dart';
import 'package:cine_list/features/watchlist/data/models/watchlist_movie_model.dart';
import 'package:cine_list/features/watchlist/presentation/cubit/watchlist_state.dart';
import 'package:cine_list/shared/models/movie_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const movie = MovieSummary(id: 42, title: 'Film');
  const series = MovieSummary(id: 42, title: 'Series', mediaType: MediaType.tv);
  test('Only the route widget and its build method belong in a screen', () {
    for (final file
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('_screen.dart'))) {
      final code = file.readAsStringSync();
      expect(
        RegExp(r'extends (?:Stateless|Stateful)Widget').allMatches(code),
        hasLength(1),
        reason: file.path,
      );
      expect(
        RegExp(r'\bWidget\s+\w+\(').allMatches(code),
        hasLength(1),
        reason: file.path,
      );
    }
  });
  test('movie and series identities round trip without colliding', () {
    final saved = [
      movie,
      series,
    ].map((item) => WatchlistMovieModel.fromMovieSummary(item)).toList();
    final state = WatchlistState(movies: saved);
    for (final item in [movie, series]) {
      final match = state.findById(item.mediaKey)!;
      expect(match.copyWith(userRating: 3).mediaType, item.mediaType);
      expect(mediaFromKey(item.mediaKey), item.identity);
      expect(
        WatchlistMovieModel.fromMap(match.toFirestoreMap()).mediaKey,
        item.mediaKey,
      );
    }
    expect(MovieReviewModel.docIdFor(movie.mediaKey, 'a'), '42_a');
    expect(MovieReviewModel.docIdFor(series.mediaKey, 'a'), 'tv_42_a');
    final legacy = MovieReviewModel.fromMap('42_a', {
      'movieId': 42,
      'isVerifiedWatch': true,
      'replyCount': 99,
    });
    expect(legacy.mediaType, MediaType.movie);
    expect(legacy.isVerifiedWatch, isFalse);
    expect(legacy.replyCount, 0);
  });
  test(
    'published lists only sync changed public fields and preserve TV types',
    () {
      final now = DateTime(2026);
      final collection = WatchlistCollectionModel(
        id: 'one',
        name: 'List',
        movieIds: [series.mediaKey],
        createdAt: now,
      );
      final state = WatchlistState(
        status: WatchlistLoadStatus.loaded,
        collections: [collection],
        movies: [WatchlistMovieModel.fromMovieSummary(series)],
      );
      final list = CuratedListModel(
        id: 'public',
        collectionId: 'one',
        authorUid: 'alice',
        authorName: 'Alice',
        title: 'List',
        movies: const [CuratedListMovie(movieId: 42, title: 'Series')],
        createdAt: now,
      );
      final updated = collectionUpdates('alice', state, [list]).single.movies;
      expect(updated.single.toMovieSummary().mediaType, MediaType.tv);
      expect(collectionUpdates('bob', state, [list]), isEmpty);
      expect(
        collectionUpdates('alice', state, [list.copyWith(movies: updated)]),
        isEmpty,
      );
    },
  );
  testWidgets('failed subscriptions offer a retry instead of an empty result', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RetryableStreamBuilder<int>(
            label: 'reports',
            subscribe: () => ++attempts == 1
                ? Stream.error(Exception('failed'))
                : Stream.value(3),
            builder: (_, snap) => Text('Reports ${snap.data ?? 0}'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reports 0'), findsNothing);
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('Reports 3'), findsOneWidget);
  });
  testWidgets(
    'a failed watchlist write keeps the review draft and blocks double submit',
    (tester) async {
      final pending = Completer<bool>();
      var submissions = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: RateReviewScreen(
            movie: movie,
            initialPublishToCommunity: true,
            initialRating: 4,
            initialText: 'Keep this draft',
            saveDraft: (draft) {
              submissions++;
              return pending.future;
            },
          ),
        ),
      );
      await tester.tap(find.text('Post'));
      await tester.pump();
      await tester.tap(find.text('Post'));
      expect(submissions, 1);
      pending.complete(false);
      await tester.pumpAndSettle();
      expect(find.text('Keep this draft'), findsOneWidget);
      expect(find.textContaining('Your draft is still here'), findsOneWidget);
      expect(find.textContaining('Verified Watch'), findsNothing);
    },
  );
  for (final width in [320, 360, 390, 768, 1024, 1440]) {
    testWidgets(
      'Review composer and toggles at width $width with enlarged text',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width.toDouble(), 800);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: MediaQuery(
              data: MediaQueryData(
                size: tester.view.physicalSize,
                textScaler: TextScaler.linear(1.4),
                viewInsets: const EdgeInsets.only(bottom: 240),
              ),
              child: const RateReviewScreen(
                movie: MovieSummary(
                  id: 42,
                  title: 'A very long movie title that needs several lines on a narrow phone',
                ),
                initialPublishToCommunity: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.byType(ToggleCard).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }
}
