import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/features/tiffin/controllers/tiffin_controller.dart';
import 'package:burrfy_kitchen/features/tiffin/models/subscription_enums.dart';

import 'segmented_status_bar.dart';
import 'tiffin_breakdown_tile.dart';

class TiffinStatsSection extends StatelessWidget {
  const TiffinStatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tiffinCtrl = Get.find<TiffinController>();
    final navCtrl = Get.find<NavigationController>();

    return AppCard(
      padding: const EdgeInsets.all(AppSizes.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: isDark ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
                ),
                child: const Icon(
                  Icons.lunch_dining_rounded,
                  size: 19,
                  color: AppColors.info,
                ),
              ),
              const SizedBox(width: AppSizes.sm + 2),
              Expanded(
                child: Text(
                  'Tiffin Subscriptions',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.sm,
                    vertical: AppSizes.xs,
                  ),
                ),
                onPressed: () {
                  tiffinCtrl.selectedStatus.value = null;
                  navCtrl.go(2);
                },
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('View all'),
                    SizedBox(width: 2),
                    Icon(Icons.chevron_right_rounded, size: 18),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.sm + AppSizes.xs),
          Obx(() {
            final tiffinErr = tiffinCtrl.errorMessage.value;
            if (tiffinErr != null && tiffinCtrl.subscriptions.isEmpty) {
              return AppEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Could not load tiffin stats',
                message: tiffinErr,
                action: AppButton(
                  label: 'Retry',
                  icon: Icons.refresh_rounded,
                  onPressed: tiffinCtrl.load,
                ),
              );
            }

            final newRequests =
                tiffinCtrl.countOf(SubscriptionStatus.newRequest);
            final active = tiffinCtrl.countOf(SubscriptionStatus.active);
            final paused = tiffinCtrl.countOf(SubscriptionStatus.paused);
            final expired = tiffinCtrl.countOf(SubscriptionStatus.expired);
            final breakdownSum = newRequests + active + paused + expired;
            final total = tiffinCtrl.totalSubscriptions.value > 0
                ? tiffinCtrl.totalSubscriptions.value
                : breakdownSum;

            final heroBg = isDark
                ? const Color(0xFF1F2733)
                : const Color(0xFFF1F6FC);
            final heroBorder = isDark
                ? AppColors.info.withValues(alpha: 0.28)
                : AppColors.info.withValues(alpha: 0.16);

            void openStatus(SubscriptionStatus status) {
              tiffinCtrl.selectedStatus.value = status;
              navCtrl.go(2);
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Hero summary banner with total & segmented status bar
                Container(
                  padding: const EdgeInsets.all(AppSizes.sm + AppSizes.xs),
                  decoration: BoxDecoration(
                    color: heroBg,
                    borderRadius: BorderRadius.circular(AppSizes.borderRadiusLg),
                    border: Border.all(color: heroBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Subscriptions',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$total',
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 26,
                                    height: 1.1,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (newRequests > 0)
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () =>
                                  openStatus(SubscriptionStatus.newRequest),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSizes.sm + 2,
                                  vertical: AppSizes.xs + 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.mark_email_unread_rounded,
                                      color: Colors.white,
                                      size: 13,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      '$newRequests new',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.sm + 2,
                                vertical: AppSizes.xs + 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success
                                    .withValues(alpha: isDark ? 0.22 : 0.14),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                total > 0
                                    ? '${((active / total) * 100).round()}% active'
                                    : 'No active plans',
                                style: const TextStyle(
                                  color: AppColors.success,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.sm + 2),
                      SegmentedStatusBar(
                        active: active,
                        newRequests: newRequests,
                        paused: paused,
                        expired: expired,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.sm + AppSizes.xs),
                // 2x2 tappable breakdown rows
                Row(
                  children: [
                    Expanded(
                      child: TiffinBreakdownTile(
                        label: 'Requests',
                        value: newRequests,
                        icon: Icons.mark_email_unread_rounded,
                        color: AppColors.primary,
                        onTap: () => openStatus(SubscriptionStatus.newRequest),
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: TiffinBreakdownTile(
                        label: 'Active',
                        value: active,
                        icon: Icons.check_circle_rounded,
                        color: AppColors.success,
                        onTap: () => openStatus(SubscriptionStatus.active),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.sm),
                Row(
                  children: [
                    Expanded(
                      child: TiffinBreakdownTile(
                        label: 'Paused',
                        value: paused,
                        icon: Icons.pause_circle_rounded,
                        color: AppColors.warning,
                        onTap: () => openStatus(SubscriptionStatus.paused),
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: TiffinBreakdownTile(
                        label: 'Expired',
                        value: expired,
                        icon: Icons.history_toggle_off_rounded,
                        color: AppColors.textSecondary,
                        onTap: () => openStatus(SubscriptionStatus.expired),
                      ),
                    ),
                  ],
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
