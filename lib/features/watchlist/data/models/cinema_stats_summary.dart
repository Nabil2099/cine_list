import 'watchlist_movie_model.dart';

class MonthlyWatchCount {
  const MonthlyWatchCount({required this.label, required this.count});

  final String label;
  final int count;
}

/// Pure analytics summary computed from the user's watchlist.
class CinemaStatsSummary {
  const CinemaStatsSummary({
    required this.totalWatched,
    required this.totalWatchesWithRewatches,
    required this.totalHours,
    required this.averageRating,
    required this.ratingCounts,
    required this.monthlyCounts,
    required this.currentMonthStreak,
    required this.topFavorites,
    required this.mostRewatched,
  });

  factory CinemaStatsSummary.fromMovies(
    List<WatchlistMovieModel> movies, {
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final watched = movies.where((m) => m.isWatched).toList();

    var totalWatches = 0;
    var totalMinutes = 0;
    var ratingSum = 0;
    var ratedCount = 0;
    final ratingCounts = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};

    for (final m in watched) {
      final watches = 1 + m.rewatchCount;
      totalWatches += watches;
      totalMinutes += (m.runtimeMinutes ?? 120) * watches;
      final r = m.userRating;
      if (r != null && r >= 1 && r <= 5) {
        ratingCounts[r] = (ratingCounts[r] ?? 0) + 1;
        ratingSum += r;
        ratedCount++;
      }
    }

    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final monthlyCounts = <MonthlyWatchCount>[];
    final activeMonths = <String>{};
    for (final m in watched) {
      final dt = m.watchedAt ?? m.addedAt;
      activeMonths.add('${dt.year}-${dt.month}');
    }

    for (var offset = 5; offset >= 0; offset--) {
      final target = DateTime(
        referenceNow.year,
        referenceNow.month - offset,
        1,
      );
      final count = watched.where((m) {
        final dt = m.watchedAt ?? m.addedAt;
        return dt.year == target.year && dt.month == target.month;
      }).length;
      monthlyCounts.add(
        MonthlyWatchCount(label: monthNames[target.month - 1], count: count),
      );
    }

    var streak = 0;
    for (var offset = 0; offset < 24; offset++) {
      final target = DateTime(
        referenceNow.year,
        referenceNow.month - offset,
        1,
      );
      if (activeMonths.contains('${target.year}-${target.month}')) {
        streak++;
      } else if (offset > 0) {
        break;
      }
    }

    final topFavorites = watched.where((m) => (m.userRating ?? 0) >= 4).toList()
      ..sort((a, b) => (b.userRating ?? 0).compareTo(a.userRating ?? 0));

    final mostRewatched = watched.where((m) => m.rewatchCount > 0).toList()
      ..sort((a, b) => b.rewatchCount.compareTo(a.rewatchCount));

    return CinemaStatsSummary(
      totalWatched: watched.length,
      totalWatchesWithRewatches: totalWatches,
      totalHours: totalMinutes / 60,
      averageRating: ratedCount > 0 ? ratingSum / ratedCount : null,
      ratingCounts: ratingCounts,
      monthlyCounts: monthlyCounts,
      currentMonthStreak: streak,
      topFavorites: topFavorites.take(10).toList(),
      mostRewatched: mostRewatched.take(10).toList(),
    );
  }

  final int totalWatched;
  final int totalWatchesWithRewatches;
  final double totalHours;
  final double? averageRating;
  final Map<int, int> ratingCounts;
  final List<MonthlyWatchCount> monthlyCounts;
  final int currentMonthStreak;
  final List<WatchlistMovieModel> topFavorites;
  final List<WatchlistMovieModel> mostRewatched;
}
