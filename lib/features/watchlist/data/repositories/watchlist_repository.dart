import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../shared/models/movie_summary.dart';
import '../models/watchlist_collection_model.dart';
import '../models/watchlist_movie_model.dart';

/// Repository managing per-user Cloud Firestore watchlist CRUD operations.
class WatchlistRepository {
  WatchlistRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _watchlistRef(String uid) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.watchlistCollection);
  }

  CollectionReference<Map<String, dynamic>> _collectionsRef(String uid) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.collectionsCollection);
  }

  Stream<List<WatchlistCollectionModel>> watchCollections(String uid) {
    return _collectionsRef(uid)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => WatchlistCollectionModel.fromMap(doc.id, doc.data()),
              )
              .toList(),
        );
  }

  Future<String> createCollection({
    required String uid,
    required String name,
  }) async {
    try {
      final doc = _collectionsRef(uid).doc();
      final collection = WatchlistCollectionModel(
        id: doc.id,
        name: name.trim(),
        createdAt: DateTime.now(),
      );
      await doc.set(collection.toFirestoreMap());
      return doc.id;
    } on FirebaseException catch (e) {
      throw WatchlistException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const WatchlistException('Could not create collection.');
    }
  }

  Future<void> deleteCollection({
    required String uid,
    required String collectionId,
  }) async {
    try {
      await _collectionsRef(uid).doc(collectionId).delete();
    } on FirebaseException catch (e) {
      throw WatchlistException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const WatchlistException('Could not delete collection.');
    }
  }

  Future<void> toggleMovieInCollection({
    required String uid,
    required String collectionId,
    required int movieId,
    required bool currentlyInCollection,
  }) async {
    try {
      await _collectionsRef(uid).doc(collectionId).update({
        'movieIds': currentlyInCollection
            ? FieldValue.arrayRemove([movieId])
            : FieldValue.arrayUnion([movieId]),
      });
    } on FirebaseException catch (e) {
      throw WatchlistException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const WatchlistException('Could not update collection.');
    }
  }

  Stream<List<WatchlistMovieModel>> watchWatchlist(String uid) {
    return _watchlistRef(uid)
        .orderBy('addedAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .asyncMap((snapshot) async {
          final movies = <int, WatchlistMovieModel>{};
          for (final doc in snapshot.docs) {
            final item = WatchlistMovieModel.fromMap(doc.data());
            if (item.movieId <= 0) continue;
            if (doc.id == item.identity.documentId) {
              movies[item.mediaKey] = item;
            } else if (item.mediaType == MediaType.tv &&
                doc.id == item.movieId.toString()) {
              // Only migrate explicitly typed legacy TV entries. Never infer a
              // type from a title or overwrite an existing destination.
              movies.putIfAbsent(item.mediaKey, () => item);
              if (!snapshot.metadata.isFromCache) {
                await _moveLegacyTv(uid, doc.reference, item);
              }
            }
          }
          return movies.values.toList();
        });
  }

  Future<void> _moveLegacyTv(
    String uid,
    DocumentReference<Map<String, dynamic>> source,
    WatchlistMovieModel item,
  ) async {
    final target = _watchlistRef(uid).doc(item.identity.documentId);
    final collections = await _collectionsRef(uid)
        .where('movieIds', arrayContains: item.movieId)
        .get();
    await _firestore.runTransaction((tx) async {
      final original = (await tx.get(source)).data();
      if (original == null ||
          original['mediaType'] != 'tv' ||
          original['movieId'] != item.movieId) {
        return;
      }
      if ((await tx.get(target)).exists) return;
      final refs = <DocumentReference<Map<String, dynamic>>, List<int>>{};
      for (final doc in collections.docs) {
        final data = (await tx.get(doc.reference)).data();
        if (data == null) continue;
        final ids = WatchlistCollectionModel.fromMap(doc.id, data).movieIds;
        if (ids.contains(item.movieId)) {
          refs[doc.reference] = ids
              .map((id) => id == item.movieId ? item.mediaKey : id)
              .toSet()
              .toList();
        }
      }
      tx.set(target, original);
      for (final entry in refs.entries) {
        tx.update(entry.key, {'movieIds': entry.value});
      }
      tx.delete(source);
    });
  }

  Future<void> saveMovie(String uid, WatchlistMovieModel movie) async {
    try {
      await _watchlistRef(uid)
          .doc(movie.identity.documentId)
          .set(movie.toFirestoreMap());
    } on FirebaseException catch (e) {
      throw WatchlistException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const WatchlistException('Could not save movie to watchlist.');
    }
  }

  Future<void> updateStatus({
    required String uid,
    required int movieId,
    required WatchlistFilterStatus status,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'status': status.value,
        'watchedAt': status == WatchlistFilterStatus.watched
            ? Timestamp.fromDate(DateTime.now())
            : null,
      };
      if (status == WatchlistFilterStatus.watched) {
        updateData['isUpNext'] = false;
      }
      await _watchlistRef(uid)
          .doc(mediaFromKey(movieId).documentId)
          .update(updateData);
    } on FirebaseException catch (e) {
      throw WatchlistException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const WatchlistException('Could not update watch status.');
    }
  }

  Future<void> markWatchedWithReview({
    required String uid,
    required int movieId,
    int? userRating,
    String? userNote,
    int? runtimeMinutes,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'status': WatchlistFilterStatus.watched.value,
        'watchedAt': Timestamp.fromDate(DateTime.now()),
        'isUpNext': false,
        'userRating': userRating,
        'userNote': userNote?.trim().isNotEmpty == true
            ? userNote!.trim()
            : null,
      };
      if (runtimeMinutes != null) {
        updateData['runtimeMinutes'] = runtimeMinutes;
      }
      await _watchlistRef(uid)
          .doc(mediaFromKey(movieId).documentId)
          .update(updateData);
    } on FirebaseException catch (e) {
      throw WatchlistException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const WatchlistException('Could not save watched status.');
    }
  }

  Future<void> toggleUpNext({
    required String uid,
    required int movieId,
    required bool isUpNext,
  }) async {
    try {
      await _watchlistRef(uid)
          .doc(mediaFromKey(movieId).documentId)
          .update({'isUpNext': isUpNext});
    } on FirebaseException catch (e) {
      throw WatchlistException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const WatchlistException('Could not update Up Next status.');
    }
  }

  Future<void> incrementRewatch({
    required String uid,
    required int movieId,
    required int nextCount,
  }) async {
    try {
      await _watchlistRef(uid).doc(mediaFromKey(movieId).documentId).update({
        'rewatchCount': nextCount,
        'watchedAt': Timestamp.fromDate(DateTime.now()),
      });
    } on FirebaseException catch (e) {
      throw WatchlistException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const WatchlistException('Could not log rewatch.');
    }
  }

  Future<String> cloneCollectionWithMovies({
    required String uid,
    required String name,
    required List<WatchlistMovieModel> moviesToSave,
    required List<int> allMovieIds,
  }) async {
    try {
      final batch = _firestore.batch();
      final collectionDoc = _collectionsRef(uid).doc();
      final collection = WatchlistCollectionModel(
        id: collectionDoc.id,
        name: name.trim(),
        movieIds: allMovieIds,
        createdAt: DateTime.now(),
      );
      batch.set(collectionDoc, collection.toFirestoreMap());

      for (final movie in moviesToSave) {
        final movieDoc = _watchlistRef(uid).doc(movie.identity.documentId);
        batch.set(movieDoc, movie.toFirestoreMap());
      }

      await batch.commit();
      return collectionDoc.id;
    } on FirebaseException catch (e) {
      throw WatchlistException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const WatchlistException('Could not clone collection.');
    }
  }

  Future<void> updateReview({
    required String uid,
    required int movieId,
    int? userRating,
    String? userNote,
  }) async {
    try {
      await _watchlistRef(uid).doc(mediaFromKey(movieId).documentId).update({
        'userRating': userRating,
        'userNote': userNote?.trim().isNotEmpty == true
            ? userNote!.trim()
            : null,
      });
    } on FirebaseException catch (e) {
      throw WatchlistException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const WatchlistException('Could not save your rating and note.');
    }
  }

  Future<void> removeMovie({required String uid, required int movieId}) async {
    try {
      await _watchlistRef(uid).doc(mediaFromKey(movieId).documentId).delete();
    } on FirebaseException catch (e) {
      throw WatchlistException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const WatchlistException('Could not remove movie from watchlist.');
    }
  }

  String _mapFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Permission denied. Please sign in again or check Firestore rules.';
      case 'unavailable':
        return 'Firestore is currently unreachable. Changes will sync when online.';
      case 'not-found':
        return 'Watchlist item was not found.';
      default:
        return e.message ?? 'Watchlist operation failed.';
    }
  }
}
