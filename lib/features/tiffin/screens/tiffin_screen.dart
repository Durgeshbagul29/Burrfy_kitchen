import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import '../../../core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_filter_bar.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../core/widgets/app_stat_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/page_header.dart';
import '../controllers/tiffin_controller.dart';
import '../models/subscription_model.dart';
import '../widgets/subscription_card.dart';

class TiffinScreen extends GetView<TiffinController> {
  const TiffinScreen({super.key});

  static const List<SubscriptionStatus?> _filters = [
    null,
    SubscriptionStatus.newRequest,
    SubscriptionStatus.active,
    SubscriptionStatus.paused,
    SubscriptionStatus.expired,
    SubscriptionStatus.cancelled,
  ];

  @override
  Widget build(BuildContext context) {
    return ContentContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'Tiffin Subscriptions',
            subtitle: 'Manage customer tiffin plans',
            actions: [
              AppButton(
                label: 'Daily Prep',
                icon: Icons.checklist_rounded,
                compact: true,
                onPressed: () => Get.toNamed(Routes.tiffinPrep),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Obx(() => ResponsiveWrap(
                minItemWidth: 165,
                maxColumns: 5,
                children: [
                  AppStatCard(
                      label: 'Total',
                      value: controller.subscriptions.length,
                      icon: Icons.lunch_dining_rounded,
                      color: AppColors.info),
                  AppStatCard(
                      label: 'New Requests',
                      value: controller.countOf(SubscriptionStatus.newRequest),
                      icon: Icons.mark_email_unread_rounded,
                      color: AppColors.primary),
                  AppStatCard(
                      label: 'Active',
                      value: controller.countOf(SubscriptionStatus.active),
                      icon: Icons.check_circle_rounded,
                      color: AppColors.success),
                  AppStatCard(
                      label: 'Paused',
                      value: controller.countOf(SubscriptionStatus.paused),
                      icon: Icons.pause_circle_rounded,
                      color: AppColors.warning),
                  AppStatCard(
                      label: 'Expired',
                      value: controller.countOf(SubscriptionStatus.expired),
                      icon: Icons.history_toggle_off_rounded,
                      color: AppColors.textSecondary),
                ],
              )),
          const SizedBox(height: 16),
          AppTextField(
            hint: 'Search by ID, customer, phone or plan',
            prefixIcon: Icons.search_rounded,
            onChanged: (v) => controller.searchQuery.value = v,
          ),
          const SizedBox(height: 12),
          Obx(() => AppFilterBar(
                labels: const ['All', 'New Requests', 'Active', 'Paused', 'Expired', 'Cancelled'],
                selectedIndex: _filters.indexOf(controller.selectedStatus.value),
                onSelected: (i) => controller.selectedStatus.value = _filters[i],
                counts: [
                  controller.subscriptions.length,
                  for (final s in _filters.skip(1)) controller.countOf(s!),
                ],
              )),
          const SizedBox(height: 16),
          Obx(() {
            if (controller.isLoading.value) return const AppShimmerList();
            final list = controller.filtered;
            if (list.isEmpty) {
              return const AppEmptyState(
                icon: Icons.lunch_dining_outlined,
                title: 'No subscriptions found',
                message: 'Try a different filter or search term.',
              );
            }
            return ResponsiveWrap(
              minItemWidth: 360,
              maxColumns: 3,
              children: [for (final s in list) SubscriptionCard(subscription: s)],
            );
          }),
        ],
      ),
    );
  }
}
