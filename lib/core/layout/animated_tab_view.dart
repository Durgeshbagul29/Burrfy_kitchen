import 'package:flutter/material.dart';

/// Preserves state for all tab children like an [IndexedStack] while animating
/// smoothly between tabs with a subtle directional slide and fade.
class AnimatedTabView extends StatefulWidget {
  const AnimatedTabView({
    super.key,
    required this.currentIndex,
    required this.children,
    this.duration = const Duration(milliseconds: 280),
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
  late final AnimationController _controller;
  late Animation<double> _animation;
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
    _animation = CurvedAnimation(parent: _controller, curve: widget.curve);
  }

  @override
  void didUpdateWidget(covariant AnimatedTabView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.curve != widget.curve) {
      _animation = CurvedAnimation(parent: _controller, curve: widget.curve);
    }

    final nextIndex = widget.currentIndex.clamp(0, widget.children.length - 1);
    if (nextIndex != _currentIndex) {
      setState(() {
        _previousIndex = _currentIndex;
        _direction = nextIndex > _currentIndex ? 1.0 : -1.0;
        _currentIndex = nextIndex;
      });
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        final t = _animation.value;
        final isTransitioning =
            _previousIndex != null && _controller.isAnimating;

        return Stack(
          fit: StackFit.expand,
          children: [
            for (int i = 0; i < widget.children.length; i++)
              _buildChild(i, t, isTransitioning),
          ],
        );
      },
    );
  }

  Widget _buildChild(int index, double t, bool isTransitioning) {
    final isCurrent = index == _currentIndex;
    final isPrevious = isTransitioning && index == _previousIndex;

    if (!isCurrent && !isPrevious) {
      return Offstage(
        offstage: true,
        child: TickerMode(
          enabled: false,
          child: widget.children[index],
        ),
      );
    }

    if (isCurrent && !isTransitioning) {
      return widget.children[index];
    }

    final opacity = isCurrent ? t : (1.0 - t);
    final dx = isCurrent ? (1.0 - t) * 0.04 * _direction : -t * 0.04 * _direction;

    return IgnorePointer(
      ignoring: !isCurrent,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: FractionalTranslation(
          translation: Offset(dx, 0),
          child: widget.children[index],
        ),
      ),
    );
  }
}
