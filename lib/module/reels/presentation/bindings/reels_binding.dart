import 'package:assignment/core/network/network_info.dart';
import 'package:assignment/core/services/video_cache_service.dart';
import 'package:assignment/module/reels/data/datasources/reels_remote_datasource.dart';
import 'package:assignment/module/reels/data/repositories/reels_repository_impl.dart';
import 'package:assignment/module/reels/domain/repositories/reels_repository.dart';
import 'package:assignment/module/reels/domain/usecases/get_reels_usecase.dart';
import 'package:assignment/module/reels/presentation/controllers/reels_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

class ReelsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<Connectivity>(() => Connectivity());
    Get.lazyPut<NetworkInfo>(() => NetworkInfoImpl(Get.find<Connectivity>()));

    Get.lazyPut<ReelsRemoteDataSource>(
      () => ReelsRemoteDataSourceImpl(FirebaseFirestore.instance),
    );

    Get.lazyPut<ReelsRepository>(
      () => ReelsRepositoryImpl(
        remoteDataSource: Get.find<ReelsRemoteDataSource>(),
        networkInfo: Get.find<NetworkInfo>(),
      ),
    );

    Get.lazyPut(() => GetReelsUseCase(Get.find<ReelsRepository>()));
    Get.lazyPut(() => GetMoreReelsUseCase(Get.find<ReelsRepository>()));

    Get.lazyPut<ReelsController>(
      () => ReelsController(
        getReelsUseCase: Get.find<GetReelsUseCase>(),
        getMoreReelsUseCase: Get.find<GetMoreReelsUseCase>(),
        cacheService: VideoCacheService.instance,
      ),
    );
  }
}
