import 'package:flutter/material.dart';

/// Preserves state for all tab children like an [IndexedStack] while animating
/// smoothly between tabs using hardware-composited slide and fade transitions.
class AnimatedTabView extends StatefulWidget {
  const AnimatedTabView({
    super.key,
    required this.currentIndex,
    required this.children,
    this.duration = const Duration(milliseconds: 340),
    this.curve = Curves.fastOutSlowIn,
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
  late final AnimationController _controller;
  late Animation<double> _animation;
  late Animation<Offset> _inSlide;
  late Animation<Offset> _outSlide;
  late int _currentIndex;
  int? _previousIndex;
  double _direction = 1.0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.currentIndex.clamp(0, widget.children.length - 1);
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..value = 1.0
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && _previousIndex != null) {
          setState(() => _previousIndex = null);
        }
      });
    _setupAnimations();
  }

  void _setupAnimations() {
    _animation = CurvedAnimation(parent: _controller, curve: widget.curve);
    _inSlide = Tween<Offset>(
      begin: Offset(0.08 * _direction, 0),
      end: Offset.zero,
    ).animate(_animation);
    _outSlide = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(-0.04 * _direction, 0),
    ).animate(_animation);
  }

  @override
  void didUpdateWidget(covariant AnimatedTabView oldWidget) {
    super.didUpdateWidget(oldWidget);
    var needsSetup = false;
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.curve != widget.curve) {
      needsSetup = true;
    }

    final nextIndex = widget.currentIndex.clamp(0, widget.children.length - 1);
    if (nextIndex != _currentIndex) {
      _previousIndex = _currentIndex;
      _direction = nextIndex > _currentIndex ? 1.0 : -1.0;
      _currentIndex = nextIndex;
      needsSetup = true;
      _controller.forward(from: 0);
    }

    if (needsSetup) {
      _setupAnimations();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTransitioning = _previousIndex != null && _controller.isAnimating;

    return Stack(
      fit: StackFit.expand,
      children: [
        for (int i = 0; i < widget.children.length; i++)
          if (i != _currentIndex && (!isTransitioning || i != _previousIndex))
            Offstage(
              offstage: true,
              child: TickerMode(
                enabled: false,
                child: RepaintBoundary(child: widget.children[i]),
              ),
            ),
        if (isTransitioning)
          IgnorePointer(
            child: SlideTransition(
              position: _outSlide,
              child: RepaintBoundary(child: widget.children[_previousIndex!]),
            ),
          ),
        if (isTransitioning)
          FadeTransition(
            opacity: _animation,
            child: SlideTransition(
              position: _inSlide,
              child: RepaintBoundary(child: widget.children[_currentIndex]),
            ),
          )
        else
          RepaintBoundary(child: widget.children[_currentIndex]),
      ],
    );
  }
}
