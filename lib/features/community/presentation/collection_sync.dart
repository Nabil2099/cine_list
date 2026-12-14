import 'package:flutter/foundation.dart';

import '../../watchlist/presentation/cubit/watchlist_state.dart';
import '../data/models/curated_list_model.dart';
import 'bloc/community_bloc.dart';

/// Publishes only changes to the public snapshot, excluding private notes.
Iterable<CommunityCuratedListMoviesSynced> collectionUpdates(
  String uid,
  WatchlistState watchlist,
  List<CuratedListModel> publishedLists,
) sync* {
  if (watchlist.status != WatchlistLoadStatus.loaded) return;
  final movies = {for (final movie in watchlist.movies) movie.mediaKey: movie};
  final collections = {
    for (final collection in watchlist.collections) collection.id: collection,
  };
  for (final list in publishedLists) {
    if (list.authorUid != uid) continue;
    final collection = collections[list.collectionId];
    if (collection == null) continue;
    final snapshot = [
      for (final id in collection.movieIds)
        if (movies[id] case final movie?)
          CuratedListMovie(
            movieId: movie.movieId,
            mediaType: movie.mediaType,
            title: movie.title,
            posterPath: movie.posterPath,
          ),
    ];
    if (snapshot.isNotEmpty && !listEquals(snapshot, list.movies)) {
      yield CommunityCuratedListMoviesSynced(listId: list.id, movies: snapshot);
    }
  }
}
