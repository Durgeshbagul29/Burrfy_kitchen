import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import '../../../controllers/tiffin_controller.dart';

class TiffinPaginationFooter extends StatelessWidget {
  const TiffinPaginationFooter({super.key, required this.controller});

  final TiffinController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Obx(() {
      if (controller.isLoadingMore.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSizes.md),
          child: Center(
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.8,
                color: AppColors.primary,
              ),
            ),
          ),
        );
      }

      if (controller.hasMore.value) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
          child: Center(
            child: TextButton.icon(
              onPressed: controller.loadMore,
              icon: const Icon(Icons.expand_more_rounded),
              label: Text(
                'Load more subscriptions (${controller.subscriptions.length}/${controller.totalSubscriptions.value})',
              ),
            ),
          ),
        );
      }

      if (controller.subscriptions.isNotEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
          child: Center(
            child: Text(
              'Showing all ${controller.subscriptions.length} subscription${controller.subscriptions.length == 1 ? '' : 's'}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        );
      }

      return const SizedBox.shrink();
    });
  }
}
