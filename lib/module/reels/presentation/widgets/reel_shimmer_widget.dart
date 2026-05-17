import 'package:assignment/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ReelShimmerWidget extends StatelessWidget {
  const ReelShimmerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppTheme.shimmerBase,
      highlightColor: AppTheme.shimmerHighlight,
      child: Container(
        color: AppTheme.shimmerBase,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(color: AppTheme.shimmerBase),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _circle(40),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _rect(100, 14),
                            const SizedBox(height: 6),
                            _rect(60, 10),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _rect(double.infinity, 12),
                    const SizedBox(height: 6),
                    _rect(200, 12),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 16,
              bottom: 120,
              child: Column(
                children: [
                  _circle(44),
                  const SizedBox(height: 16),
                  _circle(44),
                  const SizedBox(height: 16),
                  _circle(44),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppTheme.shimmerBase,
          shape: BoxShape.circle,
        ),
      );

  Widget _rect(double width, double height) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppTheme.shimmerBase,
          borderRadius: BorderRadius.circular(4),
        ),
      );
}
