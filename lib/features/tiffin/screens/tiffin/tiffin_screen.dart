import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_filter_bar.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';
import '../../controllers/tiffin_controller.dart';
import '../../models/subscription_enums.dart';
import 'widgets/subscription_card.dart';
import 'widgets/tiffin_pagination_footer.dart';
import 'widgets/tiffin_shimmer.dart';

class TiffinScreen extends StatefulWidget {
  const TiffinScreen({super.key});

  @override
  State<TiffinScreen> createState() => _TiffinScreenState();
}

class _TiffinScreenState extends State<TiffinScreen> {
  static const int _tabIndex = 2;
  static const List<SubscriptionStatus?> _filters = [
    null,
    SubscriptionStatus.active,
    SubscriptionStatus.paused,
    SubscriptionStatus.expired,
    SubscriptionStatus.cancelled,
    SubscriptionStatus.failed,
  ];

  late final TiffinController controller;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    controller = Get.find<TiffinController>();
    _scrollController = ScrollController()..addListener(_onScroll);
    if (Get.isRegistered<NavigationController>()) {
      Get.find<NavigationController>()
          .registerScrollController(_tabIndex, _scrollController);
    }
  }

  @override
  void dispose() {
    if (Get.isRegistered<NavigationController>()) {
      Get.find<NavigationController>()
          .unregisterScrollController(_tabIndex, _scrollController);
    }
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 250) {
      controller.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pad = ResponsiveHelper.isMobile(context) ? AppSizes.md : AppSizes.lg;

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
        child: RefreshIndicator(
          onRefresh: controller.load,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(pad),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      hint: 'Search by ID, customer, phone or plan',
                      prefixIcon: Icons.search_rounded,
                      onChanged: (v) => controller.searchQuery.value = v,
                    ),
                    const SizedBox(height: AppSizes.sm + AppSizes.xs),
                    Obx(() {
                      final totalCount = controller.totalSubscriptions.value >
                              controller.subscriptions.length
                          ? controller.totalSubscriptions.value
                          : controller.subscriptions.length;
                      return AppFilterBar(
                        labels: const [
                          'All',
                          'Active',
                          'Paused',
                          'Expired',
                          'Cancelled',
                          'Failed',
                        ],
                        selectedIndex:
                            _filters.indexOf(controller.selectedStatus.value),
                        onSelected: (i) => controller.selectStatus(_filters[i]),
                        counts: [
                          if (controller.selectedStatus.value == null)
                            totalCount
                          else
                            controller.countOf(controller.selectedStatus.value!),
                          for (final s in _filters.skip(1))
                            controller.selectedStatus.value == s
                                ? totalCount
                                : controller.countOf(s!),
                        ],
                      );
                    }),
                    const SizedBox(height: AppSizes.md),
                    Obx(() {
                      if (controller.isLoading.value) {
                        return const TiffinShimmer();
                      }
                      final error = controller.errorMessage.value;
                      if (error != null && controller.subscriptions.isEmpty) {
                        return AppEmptyState(
                          icon: Icons.error_outline_rounded,
                          title: 'Could not load subscriptions',
                          message: error,
                          action: AppButton(
                            label: 'Retry',
                            icon: Icons.refresh_rounded,
                            onPressed: controller.load,
                          ),
                        );
                      }
                      final list = controller.filtered;
                      if (list.isEmpty) {
                        return Column(
                          children: [
                            const AppEmptyState(
                              icon: Icons.lunch_dining_outlined,
                              title: 'No subscriptions found',
                              message: 'Try a different filter or search term.',
                            ),
                            if (controller.hasMore.value) ...[
                              const SizedBox(height: AppSizes.md),
                              TiffinPaginationFooter(controller: controller),
                            ],
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ResponsiveWrap(
                            minItemWidth: AppSizes.imgLg * 3,
                            maxColumns: 3,
                            children: [
                              for (final s in list)
                                SubscriptionCard(subscription: s),
                            ],
                          ),
                          const SizedBox(height: AppSizes.md),
                          TiffinPaginationFooter(controller: controller),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
