import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_stat_card.dart';
import 'package:burrfy_kitchen/features/tiffin/controllers/tiffin_controller.dart';
import 'package:burrfy_kitchen/features/tiffin/models/subscription_enums.dart';

class TiffinStatsSection extends StatelessWidget {
  const TiffinStatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final tiffinCtrl = Get.find<TiffinController>();
    final navCtrl = Get.find<NavigationController>();

    return AppSection(
      title: 'Tiffin Subscriptions',
      icon: Icons.lunch_dining_rounded,
      trailing: TextButton(
        onPressed: () {
          tiffinCtrl.selectedStatus.value = null;
          navCtrl.go(2);
        },
        child: const Text('View all'),
      ),
      child: Obx(() {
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

        final total = tiffinCtrl.totalSubscriptions.value > 0
            ? tiffinCtrl.totalSubscriptions.value
            : tiffinCtrl.subscriptions.length;

        return ResponsiveWrap(
          minItemWidth: AppSizes.imgLg + AppSizes.lg,
          spacing: AppSizes.sm + AppSizes.xs,
          minColumns: 2,
          maxColumns: 5,
          children: [
            AppStatCard(
              label: 'Total',
              value: total,
              icon: Icons.lunch_dining_rounded,
              color: AppColors.info,
            ),
            AppStatCard(
              label: 'New Requests',
              value: tiffinCtrl.countOf(SubscriptionStatus.newRequest),
              icon: Icons.mark_email_unread_rounded,
              color: AppColors.primary,
            ),
            AppStatCard(
              label: 'Active',
              value: tiffinCtrl.countOf(SubscriptionStatus.active),
              icon: Icons.check_circle_rounded,
              color: AppColors.success,
            ),
            AppStatCard(
              label: 'Paused',
              value: tiffinCtrl.countOf(SubscriptionStatus.paused),
              icon: Icons.pause_circle_rounded,
              color: AppColors.warning,
            ),
            AppStatCard(
              label: 'Expired',
              value: tiffinCtrl.countOf(SubscriptionStatus.expired),
              icon: Icons.history_toggle_off_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        );
      }),
    );
  }
}
