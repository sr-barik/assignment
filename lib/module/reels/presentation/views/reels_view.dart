import 'package:assignment/core/theme/app_theme.dart';
import 'package:assignment/module/reels/presentation/controllers/reels_controller.dart';
import 'package:assignment/module/reels/presentation/widgets/reel_item_widget.dart';
import 'package:assignment/module/reels/presentation/widgets/reel_shimmer_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class ReelsView extends GetView<ReelsController> {
  const ReelsView({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Obx(() => _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    switch (controller.feedState.value) {
      case ReelsFeedState.initial:
      case ReelsFeedState.loading:
        return const ReelShimmerWidget();

      case ReelsFeedState.error:
        return _ErrorState(
          message: controller.errorMessage.value,
          onRetry: controller.refresh,
        );

      case ReelsFeedState.empty:
        return const _EmptyState();

      case ReelsFeedState.success:
        return _ReelsFeed(context: context);
    }
  }
}

class _ReelsFeed extends GetWidget<ReelsController> {
  final BuildContext context;
  const _ReelsFeed({required this.context});

  @override
  Widget build(BuildContext ctx) {
    return RefreshIndicator(
      onRefresh: controller.refresh,
      color: AppTheme.accent,
      backgroundColor: AppTheme.surface,
      displacement: 60,
      child: Stack(
        children: [
          Obx(
            () => PageView.builder(
              controller: controller.pageController,
              scrollDirection: Axis.vertical,
              itemCount: controller.reels.length,
              onPageChanged: controller.onPageChanged,
              physics: const _SmoothPageScrollPhysics(),
              itemBuilder: (_, index) {
                final reel = controller.reels[index];
                return ReelItemWidget(
                  key: ValueKey(reel.id),
                  reel: reel,
                  index: index,
                );
              },
            ),
          ),
          Obx(() {
            if (!controller.isLoadingMore.value) return const SizedBox.shrink();
            return const Positioned(
              bottom: 24,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: AppTheme.primary,
                    strokeWidth: 2,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded,
                color: AppTheme.secondary, size: 64),
            const SizedBox(height: 16),
            Text(
              message.isNotEmpty ? message : 'Something went wrong.',
              style: AppTheme.captionStyle.copyWith(color: AppTheme.secondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primary,
                backgroundColor: AppTheme.surface,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Text('Try Again',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.video_library_outlined,
              color: AppTheme.secondary, size: 64),
          SizedBox(height: 16),
          Text(
            'No reels yet.\nCheck back soon!',
            style: TextStyle(color: AppTheme.secondary, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SmoothPageScrollPhysics extends PageScrollPhysics {
  const _SmoothPageScrollPhysics()
      : super(parent: const ClampingScrollPhysics());

  @override
  SpringDescription get spring => const SpringDescription(
        mass: 80,
        stiffness: 100,
        damping: 1,
      );
}
