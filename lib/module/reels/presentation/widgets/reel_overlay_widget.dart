import 'package:assignment/core/theme/app_theme.dart';
import 'package:assignment/core/utils/number_formatter.dart';
import 'package:assignment/module/reels/domain/entities/reel_entity.dart';
import 'package:assignment/module/reels/presentation/controllers/reels_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReelOverlayWidget extends GetWidget<ReelsController> {
  final ReelEntity reel;
  final int index;

  const ReelOverlayWidget({
    super.key,
    required this.reel,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: MediaQuery.of(context).size.height * 0.45,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xCC000000)],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 16,
          left: 12,
          right: 80,
          child: _BottomLeftInfo(reel: reel, index: index),
        ),
        Positioned(
          right: 8,
          bottom: 80,
          child: _ActionColumn(reel: reel, index: index),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          right: 12,
          child: _MuteButton(),
        ),
      ],
    );
  }
}

class _BottomLeftInfo extends GetWidget<ReelsController> {
  final ReelEntity reel;
  final int index;

  const _BottomLeftInfo({required this.reel, required this.index});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _avatar(),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '@${reel.username}',
                style: AppTheme.usernameStyle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        if (reel.caption.isNotEmpty) ...[
          const SizedBox(height: 6),
          _ExpandableCaption(caption: reel.caption),
        ],
      ],
    );
  }

  Widget _avatar() {
    return CircleAvatar(
      radius: 18,
      backgroundColor: AppTheme.surface,
      child: ClipOval(
        child: reel.profileImage.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: reel.profileImage,
                width: 36,
                height: 36,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => _defaultAvatar(),
              )
            : _defaultAvatar(),
      ),
    );
  }

  Widget _defaultAvatar() => const Icon(
        Icons.person,
        color: AppTheme.secondary,
        size: 20,
      );
}

class _ExpandableCaption extends StatefulWidget {
  final String caption;
  const _ExpandableCaption({required this.caption});

  @override
  State<_ExpandableCaption> createState() => _ExpandableCaptionState();
}

class _ExpandableCaptionState extends State<_ExpandableCaption> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 200),
        child: Text(
          widget.caption,
          style: AppTheme.captionStyle,
          maxLines: _expanded ? null : 2,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class _ActionColumn extends GetWidget<ReelsController> {
  final ReelEntity reel;
  final int index;

  const _ActionColumn({required this.reel, required this.index});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LikeButton(reel: reel, index: index),
        const SizedBox(height: 20),
        _ActionButton(
          icon: Icons.comment_outlined,
          label: '',
          onTap: () {},
        ),
        const SizedBox(height: 20),
        _ActionButton(
          icon: Icons.share_outlined,
          label: '',
          onTap: () {},
        ),
      ],
    );
  }
}

class _LikeButton extends GetWidget<ReelsController> {
  final ReelEntity reel;
  final int index;

  const _LikeButton({required this.reel, required this.index});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final liked = controller.isLiked(index);
      final effectiveLikes = reel.likes + (liked ? 1 : 0);
      return GestureDetector(
        onTap: () => controller.toggleLike(index),
        child: Column(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: child,
              ),
              child: Icon(
                liked ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(liked),
                color: liked ? AppTheme.accent : AppTheme.primary,
                size: 30,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              NumberFormatter.compact(effectiveLikes),
              style: AppTheme.likeCountStyle,
            ),
          ],
        ),
      );
    });
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primary, size: 28),
          if (label.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(label, style: AppTheme.likeCountStyle),
          ],
        ],
      ),
    );
  }
}

class _MuteButton extends GetWidget<ReelsController> {
  @override
  Widget build(BuildContext context) {
    return Obx(
      () => GestureDetector(
        onTap: controller.toggleMute,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: AppTheme.overlayLight,
            shape: BoxShape.circle,
          ),
          child: Icon(
            controller.isMuted.value ? Icons.volume_off : Icons.volume_up,
            color: AppTheme.primary,
            size: 20,
          ),
        ),
      ),
    );
  }
}
