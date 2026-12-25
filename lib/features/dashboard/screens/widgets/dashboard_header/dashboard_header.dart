import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/images.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/features/notifications/controllers/notifications_controller.dart';
import 'package:burrfy_kitchen/features/orders/controllers/orders_controller.dart';
import 'package:burrfy_kitchen/features/orders/models/order_enums.dart';
import 'package:burrfy_kitchen/features/profile/controllers/profile_controller.dart';
import '../../../controllers/dashboard_controller.dart';
import 'header_curve_clipper.dart';
import 'header_curve_painter.dart';
import 'kitchen_toggle_pill.dart';
import 'kitchen_watermark_layer.dart';
import 'live_clock_text.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'BK';
    if (parts.length == 1) {
      final word = parts.first;
      return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final profileCtrl = Get.find<ProfileController>();
    final notifCtrl = Get.find<NotificationsController>();
    final dashboardCtrl = Get.find<DashboardController>();
    final ordersCtrl = Get.find<OrdersController>();

    final topTint = isDark ? const Color(0xFF32241C) : const Color(0xFFF1CFC0);
    final bottomTint = isDark
        ? const Color(0xFF1C1A19)
        : const Color(0xFFFFF9F7);
    final surfaceBg = isDark ? AppColors.darkBackground : AppColors.background;
    final pillColor = isDark ? AppColors.darkCard : const Color(0xFFF4F6FA);
    final pillShadow = isDark
        ? Colors.black.withValues(alpha: 0.35)
        : Colors.black.withValues(alpha: 0.08);
    final textPrimary = isDark ? AppColors.darkText : const Color(0xFF1E2233);
    final textSecondary = isDark ? Colors.white70 : const Color(0xFF4A4E5A);
    final avatarBg = isDark ? AppColors.primary : const Color(0xFF1E2A4A);

    return Container(
      color: surfaceBg,
      child: CustomPaint(
        painter: HeaderCurvePainter(
          topColor: topTint,
          bottomColor: bottomTint,
          accentColor: AppColors.primary.withValues(
            alpha: isDark ? 0.65 : 0.72,
          ),
        ),
        child: Stack(
          children: [
            // Subtle kitchen-themed watermark elements clipped to the header curve
            Positioned.fill(
              child: IgnorePointer(
                child: ClipPath(
                  clipper: const HeaderCurveClipper(),
                  child: KitchenWatermarkLayer(isDark: isDark),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.md,
                AppSizes.sm + AppSizes.xs,
                AppSizes.md,
                AppSizes.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top bar: brand logo badge + search, notifications, initials avatar
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: Image.asset(
                            AppImages.appIconAlt,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.restaurant_rounded,
                              color: AppColors.primary,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Search orders',
                        onPressed: () => Get.toNamed(Routes.orderSearch),
                        icon: Icon(
                          Icons.search_rounded,
                          color: textPrimary,
                          size: 25,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(width: AppSizes.xs),
                      Obx(() {
                        final unread = notifCtrl.unreadCount;
                        return IconButton(
                          tooltip: 'Notifications',
                          onPressed: () => Get.toNamed(Routes.notifications),
                          visualDensity: VisualDensity.compact,
                          icon: Badge(
                            isLabelVisible: unread > 0,
                            backgroundColor: const Color(0xFFD92D20),
                            label: Text(
                              unread > 99 ? '99+' : '$unread',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: Icon(
                              Icons.notifications_none_rounded,
                              color: textPrimary,
                              size: 25,
                            ),
                          ),
                        );
                      }),
                      const SizedBox(width: AppSizes.sm),
                      Obx(() {
                        final name =
                            profileCtrl.profile.value?.name ?? 'Burrfy Kitchen';
                        return Material(
                          color: avatarBg,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              if (Get.isRegistered<NavigationController>()) {
                                Get.find<NavigationController>().go(3);
                              }
                            },
                            child: SizedBox(
                              width: 42,
                              height: 42,
                              child: Center(
                                child: Text(
                                  _initials(name),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: AppSizes.md),

                  // Balance / earnings label
                  Text(
                    'Available balance',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: AppSizes.xs / 2),

                  // Large balance value + eye visibility toggle
                  Obx(() {
                    final isVisible = dashboardCtrl.isAmountVisible.value;
                    final balance = dashboardCtrl.wallet.value.balance;
                    final formatted = isVisible
                        ? PriceFormatter.format(balance)
                        : '₹XXX.xx';

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            formatted,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: isDark ? AppColors.darkText : Colors.black87,
                              fontWeight: FontWeight.w800,
                              fontSize: 28,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: isVisible ? 'Hide balance' : 'Show balance',
                          onPressed: dashboardCtrl.toggleAmountVisibility,
                          icon: Icon(
                            isVisible
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: textSecondary,
                            size: 23,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: AppSizes.xs / 2),

                  // Live date & time
                  LiveClockText(
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: textSecondary,
                      fontSize: 12.5,
                    ),
                  ),

                  // Bottom row: subtitle count line on left + Kitchen Open/Closed toggle pill on right
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Obx(() {
                            final activeCount = ordersCtrl.orders
                                .where(
                                  (o) =>
                                      o.status == OrderStatus.newOrder ||
                                      o.status == OrderStatus.accepted ||
                                      o.status == OrderStatus.preparing ||
                                      o.status == OrderStatus.ready,
                                )
                                .length;
                            return Text.rich(
                              TextSpan(
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: textSecondary,
                                  fontSize: 13,
                                ),
                                children: [
                                  TextSpan(
                                    text: '$activeCount',
                                    style: TextStyle(
                                      color: textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ' active order${activeCount == 1 ? '' : 's'} today',
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(width: AppSizes.sm + 10),
                      Obx(() {
                        final profile = profileCtrl.profile.value;
                        final isOpen = profile?.isOpen ?? false;
                        final isBusy = profileCtrl.isTogglingStatus.value;
                        return KitchenTogglePill(
                          isOpen: isOpen,
                          isLoading: isBusy,
                          backgroundColor: pillColor,
                          shadowColor: pillShadow,
                          textColor: textPrimary,
                          onTap: profile == null || isBusy
                              ? null
                              : () => profileCtrl.setOpen(!isOpen),
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
