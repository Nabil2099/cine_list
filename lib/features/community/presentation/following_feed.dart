import '../data/models/curated_list_model.dart';
import '../data/models/movie_review_model.dart';

sealed class FeedEntry {
  const FeedEntry(this.timestamp);

  final DateTime timestamp;
}

class ReviewFeedEntry extends FeedEntry {
  ReviewFeedEntry(this.review) : super(review.createdAt);

  final MovieReviewModel review;
}

class ListFeedEntry extends FeedEntry {
  ListFeedEntry(this.list) : super(list.createdAt);

  final CuratedListModel list;
}

class OverlapMovie {
  const OverlapMovie({
    required this.movieId,
    required this.title,
    this.posterPath,
    required this.count,
  });

  final int movieId;
  final String title;
  final String? posterPath;
  final int count;
}

List<OverlapMovie> computeOverlap(
  Set<String> followingUids,
  List<MovieReviewModel> reviews,
  List<CuratedListModel> lists,
) {
  final map = <int, ({String title, String? poster, Set<String> uids})>{};

  for (final r in reviews) {
    if (!followingUids.contains(r.uid)) continue;
    final existing = map[r.mediaKey];
    if (existing == null) {
      map[r.mediaKey] = (
        title: r.movieTitle,
        poster: r.posterPath,
        uids: {r.uid},
      );
    } else {
      existing.uids.add(r.uid);
    }
  }

  for (final l in lists) {
    if (!followingUids.contains(l.authorUid)) continue;
    for (final m in l.movies) {
      final existing = map[m.mediaKey];
      if (existing == null) {
        map[m.mediaKey] = (
          title: m.title,
          poster: m.posterPath,
          uids: {l.authorUid},
        );
      } else {
        existing.uids.add(l.authorUid);
      }
    }
  }

  final items = map.entries
      .map(
        (e) => OverlapMovie(
          movieId: e.key,
          title: e.value.title,
          posterPath: e.value.poster,
          count: e.value.uids.length,
        ),
      )
      .toList();

  items.sort((a, b) => b.count.compareTo(a.count));
  return items.take(12).toList();
}
