import 'package:assignment/core/errors/failures.dart';
import 'package:assignment/module/reels/domain/entities/reel_entity.dart';

abstract class ReelsRepository {
  Future<({Failure? failure, List<ReelEntity> reels, dynamic lastDocument})>
      getReels({int limit = 10});

  Future<({Failure? failure, List<ReelEntity> reels, dynamic lastDocument})>
      getMoreReels({required dynamic lastDocument, int limit = 10});
}
