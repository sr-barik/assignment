class AppConstants {
  AppConstants._();

  static const int preloadAheadCount = 3;

  static const int keepBehindCount = 1;

  static const int reelsPageSize = 10;

  static const int paginationTriggerThreshold = 3;

  static const String videoCacheKey = 'reelsVideoCache';

  static const int maxCacheSizeMB = 300;

  static const Duration cacheMaxAge = Duration(days: 7);

  static const int maxCacheObjects = 100;
}
