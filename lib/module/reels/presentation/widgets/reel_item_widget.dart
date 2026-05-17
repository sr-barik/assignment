import 'package:assignment/module/reels/domain/entities/reel_entity.dart';
import 'package:assignment/module/reels/presentation/controllers/reels_controller.dart';
import 'package:assignment/module/reels/presentation/widgets/double_tap_like_widget.dart';
import 'package:assignment/module/reels/presentation/widgets/reel_overlay_widget.dart';
import 'package:assignment/module/reels/presentation/widgets/video_player_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReelItemWidget extends GetWidget<ReelsController> {
  final ReelEntity reel;
  final int index;

  const ReelItemWidget({
    super.key,
    required this.reel,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.onSingleTap(index),
      onDoubleTap: () => controller.onDoubleTap(index),
      child: Stack(
        fit: StackFit.expand,
        children: [
          VideoPlayerWidget(index: index),
          ReelOverlayWidget(reel: reel, index: index),
          Obx(() {
            final showHeart = controller.doubleTapLikeIndex.value == index;
            return showHeart
                ? const DoubleTapLikeWidget()
                : const SizedBox.shrink();
          }),
          Obx(() {
            final show = controller.tapIconIndex.value == index;
            if (!show) return const SizedBox.shrink();
            return _TapPlayPauseIcon(
              paused: controller.isCurrentVideoPaused.value,
            );
          }),
        ],
      ),
    );
  }
}

class _TapPlayPauseIcon extends StatefulWidget {
  final bool paused;
  const _TapPlayPauseIcon({required this.paused});

  @override
  State<_TapPlayPauseIcon> createState() => _TapPlayPauseIconState();
}

class _TapPlayPauseIconState extends State<_TapPlayPauseIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.6, end: 1.1), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 20),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.9), weight: 30),
    ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(_ctrl);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Opacity(
          opacity: _opacity.value,
          child: Transform.scale(
            scale: _scale.value,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                widget.paused ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
