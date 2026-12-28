import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';

class ResponsiveHelper {
  ResponsiveHelper._();

  static bool isMobile(BuildContext c) =>
      MediaQuery.sizeOf(c).width < AppSizes.mobileBreakpoint;
  static bool isDesktop(BuildContext c) =>
      MediaQuery.sizeOf(c).width >= AppSizes.desktopBreakpoint;
  static bool isTablet(BuildContext c) => !isMobile(c) && !isDesktop(c);
}

extension SpacedList on List<Widget> {
  List<Widget> spaced(double gap) {
    final out = <Widget>[];
    for (var i = 0; i < length; i++) {
      if (i > 0) out.add(SizedBox(height: gap));
      out.add(this[i]);
    }
    return out;
  }
}

/// Scrollable, centered, max-width page body with responsive padding.
class ContentContainer extends StatelessWidget {
  const ContentContainer({
    super.key,
    required this.child,
    this.maxWidth = AppSizes.maxContentWidth,
    this.controller,
  });

  final Widget child;
  final double maxWidth;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final pad = ResponsiveHelper.isMobile(context) ? AppSizes.md : AppSizes.lg;
    return SingleChildScrollView(
      controller: controller,
      padding: EdgeInsets.all(pad),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}

/// Lays children out in as many equal-width columns as fit `minItemWidth`.
class ResponsiveWrap extends StatelessWidget {
  const ResponsiveWrap({
    super.key,
    required this.children,
    this.minItemWidth = AppSizes.imgXl * 2,
    this.spacing = AppSizes.borderRadiusXl,
    this.minColumns = 1,
    this.maxColumns = 4,
  });

  final List<Widget> children;
  final double minItemWidth;
  final double spacing;
  final int minColumns;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, cons) {
      final w = cons.maxWidth;
      var cols = ((w + spacing) / (minItemWidth + spacing)).floor();
      cols = cols.clamp(minColumns, maxColumns);
      final itemW = (w - spacing * (cols - 1)) / cols;
      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [for (final c in children) SizedBox(width: itemW, child: c)],
      );
    });
  }
}

/// Two columns on wide screens, a single stacked column otherwise.
class TwoColumnLayout extends StatelessWidget {
  const TwoColumnLayout({
    super.key,
    required this.left,
    required this.right,
    this.breakpoint = AppSizes.mobileBreakpoint + AppSizes.imgXXl,
    this.gap = AppSizes.md,
  });

  final List<Widget> left;
  final List<Widget> right;
  final double breakpoint;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, cons) {
      if (cons.maxWidth >= breakpoint) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: left.spaced(gap))),
            SizedBox(width: gap),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: right.spaced(gap))),
          ],
        );
      }
      return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [...left, ...right].spaced(gap));
    });
  }
}
