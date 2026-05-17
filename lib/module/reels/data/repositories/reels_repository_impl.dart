import 'package:assignment/core/errors/exceptions.dart';
import 'package:assignment/core/errors/failures.dart';
import 'package:assignment/core/network/network_info.dart';
import 'package:assignment/core/utils/app_logger.dart';
import 'package:assignment/module/reels/data/datasources/reels_remote_datasource.dart';
import 'package:assignment/module/reels/domain/entities/reel_entity.dart';
import 'package:assignment/module/reels/domain/repositories/reels_repository.dart';

class ReelsRepositoryImpl implements ReelsRepository {
  final ReelsRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  const ReelsRepositoryImpl({
    required ReelsRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _networkInfo = networkInfo;

  @override
  Future<({Failure? failure, List<ReelEntity> reels, dynamic lastDocument})>
      getReels({int limit = 10}) async {
    if (!await _networkInfo.isConnected) {
      return (
        failure: const NetworkFailure(),
        reels: <ReelEntity>[],
        lastDocument: null
      );
    }

    try {
      final result = await _remoteDataSource.fetchReels(limit: limit);
      if (result.reels.isEmpty) {
        return (
          failure: const EmptyFailure(),
          reels: <ReelEntity>[],
          lastDocument: null
        );
      }
      return (
        failure: null,
        reels: result.reels,
        lastDocument: result.lastDocument,
      );
    } on ServerException catch (e) {
      AppLogger.error(e.message, tag: 'Repository');
      return (
        failure: ServerFailure(e.message),
        reels: <ReelEntity>[],
        lastDocument: null
      );
    } catch (e, st) {
      AppLogger.error('Unexpected repository error',
          error: e, stackTrace: st, tag: 'Repository');
      return (
        failure: const ServerFailure(),
        reels: <ReelEntity>[],
        lastDocument: null
      );
    }
  }

  @override
  Future<({Failure? failure, List<ReelEntity> reels, dynamic lastDocument})>
      getMoreReels({required dynamic lastDocument, int limit = 10}) async {
    if (!await _networkInfo.isConnected) {
      return (
        failure: const NetworkFailure(),
        reels: <ReelEntity>[],
        lastDocument: null
      );
    }

    try {
      final result = await _remoteDataSource.fetchMoreReels(
        lastDocument: lastDocument,
        limit: limit,
      );
      return (
        failure: null,
        reels: result.reels,
        lastDocument: result.lastDocument,
      );
    } on ServerException catch (e) {
      AppLogger.error(e.message, tag: 'Repository');
      return (
        failure: ServerFailure(e.message),
        reels: <ReelEntity>[],
        lastDocument: null
      );
    } catch (e, st) {
      AppLogger.error('Unexpected repository error',
          error: e, stackTrace: st, tag: 'Repository');
      return (
        failure: const ServerFailure(),
        reels: <ReelEntity>[],
        lastDocument: null
      );
    }
  }
}
