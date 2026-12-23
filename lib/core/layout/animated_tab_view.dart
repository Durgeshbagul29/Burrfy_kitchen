import 'package:flutter/material.dart';

/// Lazily mounts tab children and preserves their state across switches without
/// remounting subtrees or letting the previous tab bleed through.
class AnimatedTabView extends StatefulWidget {
  const AnimatedTabView({
    super.key,
    required this.currentIndex,
    required this.children,
    this.duration = const Duration(milliseconds: 220),
    this.curve = Curves.easeOutCubic,
  });

  final int currentIndex;
  final List<Widget> children;
  final Duration duration;
  final Curve curve;

  @override
  State<AnimatedTabView> createState() => _AnimatedTabViewState();
}

class _AnimatedTabViewState extends State<AnimatedTabView>
    with SingleTickerProviderStateMixin {
  static const Animation<Offset> _identitySlide =
      AlwaysStoppedAnimation<Offset>(Offset.zero);
  static const Animation<double> _identityOpacity =
      AlwaysStoppedAnimation<double>(1.0);

  late final AnimationController _controller;
  late CurvedAnimation _curvedAnimation;
  late Animation<Offset> _inSlide;
  late Animation<double> _inOpacity;
  late int _currentIndex;
  final Set<int> _activatedIndices = <int>{};
  double _direction = 1.0;

  @override
  void initState() {
    super.initState();
    _currentIndex = _safeIndex(widget.currentIndex);
    if (widget.children.isNotEmpty) {
      _activatedIndices.add(_currentIndex);
    }
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..value = 1.0;
    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    );
    _setupAnimations();
  }

  int _safeIndex(int index) {
    if (widget.children.isEmpty) return 0;
    return index.clamp(0, widget.children.length - 1);
  }

  void _setupAnimations() {
    _inSlide = Tween<Offset>(
      begin: Offset(0.03 * _direction, 0),
      end: Offset.zero,
    ).animate(_curvedAnimation);
    _inOpacity = Tween<double>(
      begin: 0.35,
      end: 1.0,
    ).animate(_curvedAnimation);
  }

  @override
  void didUpdateWidget(covariant AnimatedTabView oldWidget) {
    super.didUpdateWidget(oldWidget);
    var needsSetup = false;

    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }

    if (oldWidget.curve != widget.curve) {
      _curvedAnimation.dispose();
      _curvedAnimation = CurvedAnimation(
        parent: _controller,
        curve: widget.curve,
      );
      needsSetup = true;
    }

    if (widget.children.length < oldWidget.children.length) {
      _activatedIndices.removeWhere((i) => i >= widget.children.length);
    }

    final nextIndex = _safeIndex(widget.currentIndex);
    if (nextIndex != _currentIndex) {
      _direction = nextIndex > _currentIndex ? 1.0 : -1.0;
      _currentIndex = nextIndex;
      if (widget.children.isNotEmpty) {
        _activatedIndices.add(_currentIndex);
      }
      needsSetup = true;
      _controller.forward(from: 0);
    }

    if (needsSetup) {
      _setupAnimations();
    }
  }

  @override
  void dispose() {
    _curvedAnimation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;

    return ColoredBox(
      color: backgroundColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (int i = 0; i < widget.children.length; i++)
            Offstage(
              key: ValueKey<int>(i),
              offstage: i != _currentIndex,
              child: TickerMode(
                enabled: i == _currentIndex,
                child: IgnorePointer(
                  ignoring: i != _currentIndex,
                  child: RepaintBoundary(
                    child: ColoredBox(
                      color: backgroundColor,
                      child: SlideTransition(
                        position:
                            i == _currentIndex ? _inSlide : _identitySlide,
                        child: FadeTransition(
                          opacity:
                              i == _currentIndex ? _inOpacity : _identityOpacity,
                          child: _activatedIndices.contains(i)
                              ? widget.children[i]
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
