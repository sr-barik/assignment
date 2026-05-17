import 'dart:async';

import 'package:assignment/core/constants/app_constants.dart';
import 'package:assignment/core/errors/failures.dart';
import 'package:assignment/core/services/video_cache_service.dart';
import 'package:assignment/core/utils/app_logger.dart';
import 'package:assignment/module/reels/domain/entities/reel_entity.dart';
import 'package:assignment/module/reels/domain/usecases/get_reels_usecase.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

enum ReelsFeedState { initial, loading, success, error, empty }

class ReelsController extends GetxController with WidgetsBindingObserver {
  final GetReelsUseCase _getReelsUseCase;
  final GetMoreReelsUseCase _getMoreReelsUseCase;
  final VideoCacheService _cacheService;

  ReelsController({
    required GetReelsUseCase getReelsUseCase,
    required GetMoreReelsUseCase getMoreReelsUseCase,
    required VideoCacheService cacheService,
  })  : _getReelsUseCase = getReelsUseCase,
        _getMoreReelsUseCase = getMoreReelsUseCase,
        _cacheService = cacheService;

  final feedState = ReelsFeedState.initial.obs;
  final reels = <ReelEntity>[].obs;
  final currentIndex = 0.obs;
  final isMuted = false.obs;
  final isLoadingMore = false.obs;
  final errorMessage = ''.obs;

  final likedReels = <int, bool>{}.obs;

  final doubleTapLikeIndex = RxnInt();

  final isCurrentVideoPaused = false.obs;
  final tapIconIndex = RxnInt();

  final Map<int, VideoPlayerController> _controllers = {};

  final videoControllerVersion = 0.obs;

  final Set<int> _initialising = {};

  dynamic _lastDocument;
  bool _hasMore = true;

  late final PageController pageController;

  @override
  void onInit() {
    super.onInit();
    pageController = PageController();
    WidgetsBinding.instance.addObserver(this);
    _loadInitialReels();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    pageController.dispose();
    _disposeAllControllers();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        _pauseCurrentVideo();
        break;
      case AppLifecycleState.resumed:
        _playCurrentVideo();
        break;
      case AppLifecycleState.hidden:
        break;
    }
  }

  void onPageChanged(int index) {
    final previous = currentIndex.value;
    currentIndex.value = index;

    _pauseControllerAt(previous);
    _playControllerAt(index);
    isCurrentVideoPaused.value = false;
    tapIconIndex.value = null;
    _schedulePreload(index);
    _disposeDistantControllers(index);
    _checkPagination(index);
  }

  void onSingleTap(int index) {
    final c = _controllers[index];
    if (c == null || !c.value.isInitialized) return;

    if (c.value.isPlaying) {
      c.pause();
      isCurrentVideoPaused.value = true;
    } else {
      c.play();
      isCurrentVideoPaused.value = false;
    }

    tapIconIndex.value = index;
    Future.delayed(const Duration(milliseconds: 800), () {
      if (tapIconIndex.value == index) tapIconIndex.value = null;
    });
  }

  void toggleMute() {
    isMuted.value = !isMuted.value;
    final controller = _controllers[currentIndex.value];
    if (controller != null && controller.value.isInitialized) {
      controller.setVolume(isMuted.value ? 0 : 1);
    }
  }

  void toggleLike(int index) {
    likedReels[index] = !(likedReels[index] ?? false);
  }

  void onDoubleTap(int index) {
    if (!(likedReels[index] ?? false)) {
      toggleLike(index);
    }
    doubleTapLikeIndex.value = index;
    Future.delayed(const Duration(milliseconds: 900), () {
      if (doubleTapLikeIndex.value == index) {
        doubleTapLikeIndex.value = null;
      }
    });
  }

  @override
  Future<void> refresh() async {
    _disposeAllControllers();
    _lastDocument = null;
    _hasMore = true;
    reels.clear();
    currentIndex.value = 0;
    likedReels.clear();
    await _loadInitialReels();
  }

  VideoPlayerController? controllerAt(int index) => _controllers[index];

  bool isLiked(int index) => likedReels[index] ?? false;

  Future<void> _loadInitialReels() async {
    feedState.value = ReelsFeedState.loading;

    final result = await _getReelsUseCase(limit: AppConstants.reelsPageSize);

    if (result.failure != null) {
      _handleFailure(result.failure!);
      return;
    }

    reels.assignAll(result.reels);
    _lastDocument = result.lastDocument;
    _hasMore = result.reels.length >= AppConstants.reelsPageSize;
    feedState.value = ReelsFeedState.success;

    await _initController(0);
    _schedulePreload(0);
  }

  Future<void> _loadMoreReels() async {
    if (isLoadingMore.value || !_hasMore || _lastDocument == null) return;

    isLoadingMore.value = true;
    final result = await _getMoreReelsUseCase(
      lastDocument: _lastDocument,
      limit: AppConstants.reelsPageSize,
    );
    isLoadingMore.value = false;

    if (result.failure != null) {
      AppLogger.warning(result.failure!.message, tag: 'Controller');
      return;
    }

    if (result.reels.isEmpty) {
      _hasMore = false;
      return;
    }

    reels.addAll(result.reels);
    _lastDocument = result.lastDocument;
    _hasMore = result.reels.length >= AppConstants.reelsPageSize;
  }

  void _checkPagination(int index) {
    final remaining = reels.length - index - 1;
    if (remaining <= AppConstants.paginationTriggerThreshold) {
      _loadMoreReels();
    }
  }

  void _handleFailure(Failure failure) {
    switch (failure) {
      case EmptyFailure():
        feedState.value = ReelsFeedState.empty;
      case NetworkFailure():
      case ServerFailure():
      case CacheFailure():
      case VideoFailure():
        errorMessage.value = failure.message;
        feedState.value = ReelsFeedState.error;
    }
  }

  Future<void> _initController(int index) async {
    if (index < 0 || index >= reels.length) return;
    if (_controllers.containsKey(index)) return;
    if (_initialising.contains(index)) return;

    _initialising.add(index);
    final reel = reels[index];

    try {
      VideoPlayerController controller;

      final cachedFile = await _cacheService.getCachedFile(reel.videoUrl);
      if (cachedFile != null) {
        controller = VideoPlayerController.file(cachedFile);
      } else {
        controller = VideoPlayerController.networkUrl(
          Uri.parse(reel.videoUrl),
          videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
        );
      }

      await controller.initialize();
      controller.setLooping(true);
      controller.setVolume(isMuted.value ? 0 : 1);

      if (_shouldKeepController(index)) {
        _controllers[index] = controller;

        if (index == currentIndex.value) {
          controller.play();
        }

        videoControllerVersion.value++;
      } else {
        controller.dispose();
      }
    } catch (e, st) {
      AppLogger.error(
        'Failed to init controller at $index',
        error: e,
        stackTrace: st,
        tag: 'Controller',
      );
    } finally {
      _initialising.remove(index);
    }
  }

  void _schedulePreload(int fromIndex) {
    for (int i = fromIndex;
        i <= fromIndex + AppConstants.preloadAheadCount;
        i++) {
      if (i < reels.length) {
        _initController(i);
        if (i > fromIndex && !_controllers.containsKey(i)) {
          _cacheService.prewarm(reels[i].videoUrl);
        }
      }
    }
  }

  void _playCurrentVideo() => _playControllerAt(currentIndex.value);
  void _pauseCurrentVideo() => _pauseControllerAt(currentIndex.value);

  void _playControllerAt(int index) {
    final c = _controllers[index];
    if (c != null && c.value.isInitialized && !c.value.isPlaying) {
      c.setVolume(isMuted.value ? 0 : 1);
      c.play();
    }
  }

  void _pauseControllerAt(int index) {
    final c = _controllers[index];
    if (c != null && c.value.isPlaying) {
      c.pause();
    }
  }

  void _disposeDistantControllers(int currentIdx) {
    final toDispose = _controllers.keys.where((i) {
      return i < currentIdx - AppConstants.keepBehindCount ||
          i > currentIdx + AppConstants.preloadAheadCount;
    }).toList();

    for (final i in toDispose) {
      _controllers.remove(i)?.dispose();
      AppLogger.info('Disposed controller at $i', tag: 'Controller');
    }
  }

  void _disposeAllControllers() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _controllers.clear();
    _initialising.clear();
  }

  bool _shouldKeepController(int index) {
    final cur = currentIndex.value;
    return index >= cur - AppConstants.keepBehindCount &&
        index <= cur + AppConstants.preloadAheadCount;
  }
}
