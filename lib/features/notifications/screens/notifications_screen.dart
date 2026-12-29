import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_filter_bar.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../core/widgets/page_header.dart';
import '../controllers/notifications_controller.dart';
import '../widgets/notification_tile.dart';
import '../widgets/notifications_pagination_footer.dart';

class NotificationsScreen extends GetView<NotificationsController> {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSizes.sm + AppSizes.xs),
            child: Obx(() => AppButton(
                  label: 'Mark all read',
                  icon: Icons.done_all_rounded,
                  type: AppButtonType.outlined,
                  compact: true,
                  onPressed:
                      controller.unreadCount == 0 ? null : controller.markAllRead,
                )),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: controller.load,
          child: ContentContainer(
            maxWidth: AppSizes.desktopBreakpoint - AppSizes.imgXXl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PageHeader(
                title: 'Updates',
                subtitle: 'Orders, subscriptions and payments',
              ),
              const SizedBox(height: AppSizes.md),
              Obx(() => AppFilterBar(
                    labels: const ['All', 'Unread', 'Read'],
                    selectedIndex: controller.filter.value,
                    onSelected: (i) => controller.filter.value = i,
                    counts: [
                      controller.items.length,
                      controller.unreadCount,
                      controller.readCount,
                    ],
                  )),
              const SizedBox(height: AppSizes.md),
              Obx(() {
                if (controller.isLoading.value) {
                  return Column(
                    children: [
                      ...List.generate(
                        4,
                        (_) => const Padding(
                          padding: EdgeInsets.only(
                            bottom: AppSizes.sm + AppSizes.xs,
                          ),
                          child: AppShimmer(height: AppSizes.xl * 3),
                        ),
                      ),
                    ],
                  );
                }
                final error = controller.errorMessage.value;
                if (error != null && controller.items.isEmpty) {
                  return AppEmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Could not load notifications',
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
                  return const AppEmptyState(
                    icon: Icons.notifications_off_outlined,
                    title: 'No notifications',
                    message: 'You are all caught up.',
                  );
                }
                return Column(
                  children: [
                    for (final n in list)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSizes.sm + AppSizes.xs,
                        ),
                        child: NotificationTile(
                          notification: n,
                          controller: controller,
                        ),
                      ),
                  ],
                );
              }),
            ],
          ),
        ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: NotificationsPaginationFooter(controller: controller),
      ),
    );
  }
}
