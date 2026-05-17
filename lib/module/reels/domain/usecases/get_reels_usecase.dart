import 'package:assignment/core/errors/failures.dart';
import 'package:assignment/module/reels/domain/entities/reel_entity.dart';
import 'package:assignment/module/reels/domain/repositories/reels_repository.dart';

class GetReelsUseCase {
  final ReelsRepository _repository;

  const GetReelsUseCase(this._repository);

  Future<({Failure? failure, List<ReelEntity> reels, dynamic lastDocument})>
      call({int limit = 10}) {
    return _repository.getReels(limit: limit);
  }
}

class GetMoreReelsUseCase {
  final ReelsRepository _repository;

  const GetMoreReelsUseCase(this._repository);

  Future<({Failure? failure, List<ReelEntity> reels, dynamic lastDocument})>
      call({required dynamic lastDocument, int limit = 10}) {
    return _repository.getMoreReels(lastDocument: lastDocument, limit: limit);
  }
}
