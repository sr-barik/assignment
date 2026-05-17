import 'package:assignment/core/constants/firestore_constants.dart';
import 'package:assignment/core/errors/exceptions.dart';
import 'package:assignment/core/utils/app_logger.dart';
import 'package:assignment/module/reels/data/models/reel_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract class ReelsRemoteDataSource {
  Future<({List<ReelModel> reels, DocumentSnapshot? lastDocument})> fetchReels({
    int limit = 10,
  });

  Future<({List<ReelModel> reels, DocumentSnapshot? lastDocument})>
      fetchMoreReels({
    required DocumentSnapshot lastDocument,
    int limit = 10,
  });
}

class ReelsRemoteDataSourceImpl implements ReelsRemoteDataSource {
  final FirebaseFirestore _firestore;

  const ReelsRemoteDataSourceImpl(this._firestore);

  CollectionReference<Map<String, dynamic>> get _reelsRef =>
      _firestore.collection(FirestoreConstants.reelsCollection);

  @override
  Future<({List<ReelModel> reels, DocumentSnapshot? lastDocument})> fetchReels({
    int limit = 10,
  }) async {
    try {
      final snapshot = await _reelsRef
          .orderBy(FirestoreConstants.fieldCreatedAt, descending: true)
          .limit(limit)
          .get();

      return _parseSnapshot(snapshot);
    } on FirebaseException catch (e, st) {
      AppLogger.error('Firestore fetchReels failed',
          error: e, stackTrace: st, tag: 'DataSource');
      throw ServerException(message: e.message ?? 'Firestore error');
    } catch (e, st) {
      AppLogger.error('Unexpected fetchReels error',
          error: e, stackTrace: st, tag: 'DataSource');
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<({List<ReelModel> reels, DocumentSnapshot? lastDocument})>
      fetchMoreReels({
    required DocumentSnapshot lastDocument,
    int limit = 10,
  }) async {
    try {
      final snapshot = await _reelsRef
          .orderBy(FirestoreConstants.fieldCreatedAt, descending: true)
          .startAfterDocument(lastDocument)
          .limit(limit)
          .get();

      return _parseSnapshot(snapshot);
    } on FirebaseException catch (e, st) {
      AppLogger.error('Firestore fetchMoreReels failed',
          error: e, stackTrace: st, tag: 'DataSource');
      throw ServerException(message: e.message ?? 'Firestore error');
    } catch (e, st) {
      AppLogger.error('Unexpected fetchMoreReels error',
          error: e, stackTrace: st, tag: 'DataSource');
      throw ServerException(message: e.toString());
    }
  }

  ({List<ReelModel> reels, DocumentSnapshot? lastDocument}) _parseSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final reels = snapshot.docs
        .map(ReelModel.fromDocument)
        .where((r) => r.videoUrl.isNotEmpty)
        .toList();

    final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
    return (reels: reels, lastDocument: lastDoc);
  }
}
