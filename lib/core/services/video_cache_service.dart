import 'dart:async';
import 'dart:io';

import 'package:assignment/core/constants/app_constants.dart';
import 'package:assignment/core/utils/app_logger.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class VideoCacheManager {
  VideoCacheManager._();

  static final CacheManager instance = CacheManager(
    Config(
      AppConstants.videoCacheKey,
      stalePeriod: AppConstants.cacheMaxAge,
      maxNrOfCacheObjects: AppConstants.maxCacheObjects,
      repo: JsonCacheInfoRepository(databaseName: AppConstants.videoCacheKey),
      fileService: HttpFileService(),
    ),
  );
}

class VideoCacheService {
  const VideoCacheService._();

  static const VideoCacheService _instance = VideoCacheService._();
  static VideoCacheService get instance => _instance;

  Future<File?> getCachedFile(String url) async {
    try {
      final fileInfo = await VideoCacheManager.instance.getFileFromCache(url);
      if (fileInfo != null) {
        AppLogger.info('Cache hit: $url', tag: 'VideoCache');
        return fileInfo.file;
      }

      AppLogger.info('Cache miss — downloading: $url', tag: 'VideoCache');
      final downloaded = await VideoCacheManager.instance.getSingleFile(url);
      return downloaded;
    } catch (e, st) {
      AppLogger.error('Cache error for $url', error: e, stackTrace: st, tag: 'VideoCache');
      return null;
    }
  }

  void prewarm(String url) {
    unawaited(_prewarmAsync(url));
  }

  Future<void> _prewarmAsync(String url) async {
    try {
      await VideoCacheManager.instance.downloadFile(url);
    } catch (e) {
      AppLogger.warning('Prewarm failed for $url: $e', tag: 'VideoCache');
    }
  }

  Future<void> clearCache() => VideoCacheManager.instance.emptyCache();
}
