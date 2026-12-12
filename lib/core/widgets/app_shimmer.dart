import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';

/// Lightweight pulsing placeholder used while mock data "loads".
class AppShimmer extends StatefulWidget {
  const AppShimmer(
      {super.key,
      this.height = AppSizes.imgLg,
      this.width,
      this.radius = AppSizes.borderRadiusXl});

  final double height;
  final double? width;
  final double radius;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.4, end: 1).animate(_controller),
      child: Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: Theme.of(context).dividerColor,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

class AppShimmerList extends StatelessWidget {
  const AppShimmerList({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) => ResponsiveWrap(
        minItemWidth: AppSizes.imgLg * 3,
        maxColumns: 3,
        children: List.generate(
            count, (_) => const AppShimmer(height: AppSizes.imgXXl - AppSizes.sm)),
      );
}
