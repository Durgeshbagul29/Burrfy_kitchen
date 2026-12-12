import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_filter_bar.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../core/widgets/app_text_field.dart';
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiffin Subscriptions'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSizes.sm + AppSizes.xs),
            child: AppButton(
              label: 'Daily Prep',
              icon: Icons.checklist_rounded,
              compact: true,
              onPressed: () => Get.toNamed(Routes.tiffinPrep),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ContentContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                hint: 'Search by ID, customer, phone or plan',
                prefixIcon: Icons.search_rounded,
                onChanged: (v) => controller.searchQuery.value = v,
              ),
              const SizedBox(height: AppSizes.sm + AppSizes.xs),
              Obx(() => AppFilterBar(
                    labels: const [
                      'All',
                      'New Requests',
                      'Active',
                      'Paused',
                      'Expired',
                      'Cancelled',
                    ],
                    selectedIndex:
                        _filters.indexOf(controller.selectedStatus.value),
                    onSelected: (i) =>
                        controller.selectedStatus.value = _filters[i],
                    counts: [
                      controller.subscriptions.length,
                      for (final s in _filters.skip(1)) controller.countOf(s!),
                    ],
                  )),
              const SizedBox(height: AppSizes.md),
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
                  minItemWidth: AppSizes.imgLg * 3,
                  maxColumns: 3,
                  children: [
                    for (final s in list) SubscriptionCard(subscription: s)
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
