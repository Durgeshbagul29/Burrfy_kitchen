import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'navigation_controller.dart';

/// Floating dark bottom navigation bar with a smooth animated concave notch
/// and a glowing circular active indicator.
class CurvedBottomNavBar extends StatefulWidget {
  const CurvedBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.duration = const Duration(milliseconds: 340),
    this.curve = Curves.easeOutCubic,
  });

  final List<NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Duration duration;
  final Curve curve;

  @override
  State<CurvedBottomNavBar> createState() => _CurvedBottomNavBarState();
}

class _CurvedBottomNavBarState extends State<CurvedBottomNavBar>
    with SingleTickerProviderStateMixin {
  static const double _barHeight = 64.0;
  static const double _topProtrusion = 18.0;
  static const double _totalHeight = _barHeight + _topProtrusion;
  static const double _circleSize = 50.0;
  static const double _circleCenterY = 25.0;
  static const double _innerHorizontalPad = 10.0;

  late final AnimationController _controller;
  late Animation<double> _positionAnim;
  double _currentPosition = 0;

  @override
  void initState() {
    super.initState();
    _currentPosition = widget.currentIndex.toDouble();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _positionAnim = AlwaysStoppedAnimation<double>(_currentPosition);
  }

  @override
  void didUpdateWidget(covariant CurvedBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.currentIndex != widget.currentIndex) {
      _animateTo(widget.currentIndex.toDouble());
    }
  }

  void _animateTo(double target) {
    final start = _positionAnim.value;
    _positionAnim = Tween<double>(begin: start, end: target).animate(
      CurvedAnimation(parent: _controller, curve: widget.curve),
    )..addListener(() {
        _currentPosition = _positionAnim.value;
      });
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barColor = isDark ? const Color(0xFF1E1E22) : const Color(0xFF141416);
    const inactiveColor = Color(0xFF8E8E93);
    final safeIndex = widget.currentIndex.clamp(0, widget.items.length - 1);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: SizedBox(
          height: _totalHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final itemCount = widget.items.length;
              final slotWidth =
                  (width - _innerHorizontalPad * 2) / itemCount;

              return AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final pos = _positionAnim.value;
                  final circleCenterX =
                      _innerHorizontalPad + (pos + 0.5) * slotWidth;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Curved dark bar with animated concave notch
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _CurvedNavBarPainter(
                            centerX: circleCenterX,
                            barColor: barColor,
                            barTop: _topProtrusion,
                            showBorder: isDark,
                          ),
                        ),
                      ),

                      // Floating active orange circle
                      Positioned(
                        left: circleCenterX - _circleSize / 2,
                        top: _circleCenterY - _circleSize / 2,
                        width: _circleSize,
                        height: _circleSize,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.36),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                switchInCurve: Curves.easeOutBack,
                                switchOutCurve: Curves.easeIn,
                                transitionBuilder: (child, anim) =>
                                    FadeTransition(
                                  opacity: anim,
                                  child: ScaleTransition(
                                    scale: Tween<double>(begin: 0.8, end: 1.0)
                                        .animate(anim),
                                    child: child,
                                  ),
                                ),
                                child: Icon(
                                  widget.items[safeIndex].selectedIcon,
                                  key: ValueKey<int>(safeIndex),
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Tap targets & inactive icons
                      Positioned(
                        left: _innerHorizontalPad,
                        right: _innerHorizontalPad,
                        top: _topProtrusion,
                        bottom: 0,
                        child: Row(
                          children: [
                            for (int i = 0; i < itemCount; i++)
                              Expanded(
                                child: _NavBarItemButton(
                                  item: widget.items[i],
                                  isSelected: i == safeIndex,
                                  opacity: (pos - i).abs().clamp(0.0, 1.0),
                                  inactiveColor: inactiveColor,
                                  onTap: () => widget.onTap(i),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavBarItemButton extends StatelessWidget {
  const _NavBarItemButton({
    required this.item,
    required this.isSelected,
    required this.opacity,
    required this.inactiveColor,
    required this.onTap,
  });

  final NavItem item;
  final bool isSelected;
  final double opacity;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: Tooltip(
        message: item.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Center(
            child: Opacity(
              opacity: opacity,
              child: Icon(
                item.icon,
                color: inactiveColor,
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CurvedNavBarPainter extends CustomPainter {
  const _CurvedNavBarPainter({
    required this.centerX,
    required this.barColor,
    required this.barTop,
    required this.showBorder,
  });

  final double centerX;
  final Color barColor;
  final double barTop;
  final bool showBorder;

  static const double _topRadius = 14.0;
  static const double _bottomRadius = 26.0;
  static const double _notchHalfWidth = 44.0;
  static const double _notchBottomY = 56.0;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final leftEdge = math.max(_topRadius, centerX - _notchHalfWidth);
    final rightEdge = math.min(w - _topRadius, centerX + _notchHalfWidth);
    final s1 = centerX - leftEdge;
    final s2 = rightEdge - centerX;

    final path = Path()
      ..moveTo(0, barTop + _topRadius)
      ..quadraticBezierTo(0, barTop, _topRadius, barTop)
      ..lineTo(leftEdge, barTop)
      ..cubicTo(
        leftEdge + s1 * 0.30,
        barTop,
        centerX - s1 * 0.68,
        _notchBottomY,
        centerX,
        _notchBottomY,
      )
      ..cubicTo(
        centerX + s2 * 0.68,
        _notchBottomY,
        rightEdge - s2 * 0.30,
        barTop,
        rightEdge,
        barTop,
      )
      ..lineTo(w - _topRadius, barTop)
      ..quadraticBezierTo(w, barTop, w, barTop + _topRadius)
      ..lineTo(w, h - _bottomRadius)
      ..quadraticBezierTo(w, h, w - _bottomRadius, h)
      ..lineTo(_bottomRadius, h)
      ..quadraticBezierTo(0, h, 0, h - _bottomRadius)
      ..close();

    // Soft drop shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.save();
    canvas.translate(0, 6);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    // Main bar fill
    final fillPaint = Paint()
      ..color = barColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    if (showBorder) {
      final borderPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.07)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawPath(path, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CurvedNavBarPainter oldDelegate) {
    return oldDelegate.centerX != centerX ||
        oldDelegate.barColor != barColor ||
        oldDelegate.barTop != barTop ||
        oldDelegate.showBorder != showBorder;
  }
}
