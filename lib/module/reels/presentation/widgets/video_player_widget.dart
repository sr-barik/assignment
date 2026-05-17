import 'package:assignment/core/theme/app_theme.dart';
import 'package:assignment/module/reels/presentation/controllers/reels_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerWidget extends StatelessWidget {
  final int index;

  const VideoPlayerWidget({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ReelsController>();

    return Obx(() {
      controller.videoControllerVersion.value;

      final ctrl = controller.controllerAt(index);

      if (ctrl == null || !ctrl.value.isInitialized) {
        return _buildBuffering();
      }

      return Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: ctrl.value.size.width,
              height: ctrl.value.size.height,
              child: VideoPlayer(ctrl),
            ),
          ),
          if (ctrl.value.isBuffering)
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: AppTheme.overlayLight,
                  shape: BoxShape.circle,
                ),
                child: const CircularProgressIndicator(
                  color: AppTheme.primary,
                  strokeWidth: 2.5,
                ),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildBuffering() => Container(
        color: AppTheme.background,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppTheme.overlayLight,
              shape: BoxShape.circle,
            ),
            child: const CircularProgressIndicator(
              color: AppTheme.primary,
              strokeWidth: 2.5,
            ),
          ),
        ),
      );
}
