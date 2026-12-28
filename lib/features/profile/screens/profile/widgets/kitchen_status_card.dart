import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/profile/controllers/profile_controller.dart';

class KitchenStatusCard extends GetView<ProfileController> {
  const KitchenStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppSection(
      title: 'Kitchen Status',
      icon: Icons.storefront_outlined,
      child: Obx(() {
        final profile = controller.profile.value;
        final isOpen = profile?.isOpen ?? false;
        final isBusy = controller.isTogglingStatus.value;

        return InkWell(
          borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
          onTap: profile == null || isBusy
              ? null
              : () => controller.setOpen(!isOpen),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.xs + 2),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: (isOpen ? AppColors.success : AppColors.error)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
                  ),
                  child: Icon(
                    isOpen
                        ? Icons.check_circle_outline_rounded
                        : Icons.pause_circle_outline_rounded,
                    color: isOpen ? AppColors.success : AppColors.error,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSizes.sm + AppSizes.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Accepting Orders',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isOpen
                            ? 'Kitchen is currently open for orders'
                            : 'Kitchen is temporarily closed',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                isBusy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Switch(
                        value: isOpen,
                        activeThumbColor: Colors.white,
                        activeTrackColor: AppColors.success,
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor:
                            AppColors.error.withValues(alpha: 0.45),
                        trackOutlineColor:
                            const WidgetStatePropertyAll(Colors.transparent),
                        onChanged: profile == null
                            ? null
                            : (val) => controller.setOpen(val),
                      ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
