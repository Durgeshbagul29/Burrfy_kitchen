import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'modern_tab_item.dart';

class ModernMenuTabBar extends StatelessWidget {
  const ModernMenuTabBar({
    super.key,
    required this.controller,
  });

  final TabController controller;

  static const _tabs = <({IconData icon, String label})>[
    (icon: Icons.restaurant_menu_rounded, label: 'Items'),
    (icon: Icons.add_circle_outline_rounded, label: 'Add-ons'),
    (icon: Icons.category_outlined, label: 'Category'),
    (icon: Icons.star_outline_rounded, label: 'Reviews'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final trackColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.045);
    final borderColor = theme.dividerColor.withValues(alpha: isDark ? 0.5 : 0.7);
    final animation = controller.animation!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.md,
        AppSizes.xs,
        AppSizes.md,
        AppSizes.sm + 2,
      ),
      child: Container(
        height: 48,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: trackColor,
          borderRadius: BorderRadius.circular(AppSizes.borderRadiusXl),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final animValue = animation.value.clamp(
              0.0,
              (_tabs.length - 1).toDouble(),
            );

            return TabBar(
              controller: controller,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              labelPadding: EdgeInsets.zero,
              splashBorderRadius:
                  BorderRadius.circular(AppSizes.borderRadiusLg - 2),
              overlayColor: WidgetStateProperty.all(
                AppColors.primary.withValues(alpha: 0.08),
              ),
              indicator: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFF9A44),
                    AppColors.primary,
                    AppColors.primaryDark,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    BorderRadius.circular(AppSizes.borderRadiusLg - 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(
                      alpha: isDark ? 0.40 : 0.32,
                    ),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              tabs: List.generate(_tabs.length, (index) {
                final progress =
                    (1.0 - (animValue - index).abs()).clamp(0.0, 1.0);
                final tab = _tabs[index];

                return ModernTabItem(
                  icon: tab.icon,
                  label: tab.label,
                  progress: progress,
                );
              }),
            );
          },
        ),
      ),
    );
  }
}
