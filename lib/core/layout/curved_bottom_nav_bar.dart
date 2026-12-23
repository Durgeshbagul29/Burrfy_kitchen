import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'navigation_controller.dart';

/// Floating theme-aware bottom navigation bar with a smooth liquid-wave
/// sliding active indicator and compact icon + label items.
class CurvedBottomNavBar extends StatefulWidget {
  const CurvedBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.duration = const Duration(milliseconds: 360),
    this.curve = Curves.fastOutSlowIn,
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
  static const double _barRadius = 24.0;
  static const double _innerPadH = 8.0;
  static const double _innerPadV = 6.0;

  late final AnimationController _controller;
  late CurvedAnimation _curvedAnimation;
  late Animation<double> _positionAnim;

  @override
  void initState() {
    super.initState();
    final initial = widget.items.isEmpty
        ? 0.0
        : widget.currentIndex.clamp(0, widget.items.length - 1).toDouble();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    );
    _positionAnim = AlwaysStoppedAnimation<double>(initial);
  }

  @override
  void didUpdateWidget(covariant CurvedBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.curve != widget.curve) {
      final current = _positionAnim.value;
      _curvedAnimation.dispose();
      _curvedAnimation = CurvedAnimation(
        parent: _controller,
        curve: widget.curve,
      );
      _positionAnim = AlwaysStoppedAnimation<double>(current);
    }
    if (oldWidget.currentIndex != widget.currentIndex && widget.items.isNotEmpty) {
      _animateTo(
        widget.currentIndex.clamp(0, widget.items.length - 1).toDouble(),
      );
    }
  }

  void _animateTo(double target) {
    final start = _positionAnim.value;
    if (start == target) return;
    _positionAnim = Tween<double>(begin: start, end: target).animate(
      _curvedAnimation,
    );
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _curvedAnimation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final barColor = theme.cardColor;
    final borderColor =
        isDark ? Colors.white.withValues(alpha: 0.08) : theme.dividerColor;
    final shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.36)
        : Colors.black.withValues(alpha: 0.08);
    final activeColor = theme.colorScheme.primary;
    final inactiveColor = isDark
        ? AppColors.darkText.withValues(alpha: 0.58)
        : AppColors.textSecondary;
    final safeIndex = widget.currentIndex.clamp(0, widget.items.length - 1);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Container(
          height: _barHeight,
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: BorderRadius.circular(_barRadius),
            border: Border.all(color: borderColor, width: 1),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: _innerPadH,
            vertical: _innerPadV,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final itemCount = widget.items.length;
              final slotWidth = constraints.maxWidth / itemCount;

              return AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final pos = _positionAnim.value;
                  final wave = _controller.isAnimating
                      ? math.sin(math.pi * _controller.value)
                      : 0.0;

                  return Stack(
                    children: [
                      // Smooth sliding wave pill indicator
                      Positioned(
                        left: pos * slotWidth,
                        top: 0,
                        bottom: 0,
                        width: slotWidth,
                        child: IgnorePointer(
                          child: Transform.scale(
                            scaleX: 1.0 + wave * 0.08,
                            scaleY: 1.0 - wave * 0.04,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: activeColor.withValues(
                                  alpha: isDark ? 0.18 : 0.12,
                                ),
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Tab items (icon + small label)
                      Row(
                        children: [
                          for (int i = 0; i < itemCount; i++)
                            Expanded(
                              child: _NavBarItemButton(
                                item: widget.items[i],
                                isSelected: i == safeIndex,
                                proximity:
                                    (1.0 - (pos - i).abs()).clamp(0.0, 1.0),
                                activeColor: activeColor,
                                inactiveColor: inactiveColor,
                                onTap: () => widget.onTap(i),
                              ),
                            ),
                        ],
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
    required this.proximity,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  final NavItem item;
  final bool isSelected;
  final double proximity;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final itemColor =
        Color.lerp(inactiveColor, activeColor, proximity) ?? inactiveColor;
    final labelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: 11,
          height: 1.15,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: itemColor,
        );

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.scale(
                scale: 1.0 + proximity * 0.08,
                child: Icon(
                  isSelected ? item.selectedIcon : item.icon,
                  color: itemColor,
                  size: 22,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
