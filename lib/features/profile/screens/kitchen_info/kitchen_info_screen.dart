import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import '../../controllers/kitchen_profile_controller.dart';
import '../profile/widgets/profile_shimmer.dart';
import 'widgets/kitchen_info_activity_card.dart';
import 'widgets/kitchen_info_bank_card.dart';
import 'widgets/kitchen_info_compliance_card.dart';
import 'widgets/kitchen_info_contact_card.dart';
import 'widgets/kitchen_info_hero_card.dart';
import 'widgets/kitchen_info_modules_card.dart';
import 'widgets/kitchen_info_order_settings_card.dart';
import 'widgets/kitchen_info_owner_card.dart';
import 'widgets/kitchen_info_schedule_card.dart';
import 'widgets/kitchen_info_services_card.dart';
import 'widgets/kitchen_info_stats_grid.dart';

class KitchenInfoScreen extends GetView<KitchenProfileController> {
  const KitchenInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitchen Info'),
        actions: [
          Obx(() => IconButton(
                tooltip: 'Refresh',
                onPressed: controller.isLoading.value
                    ? null
                    : () => controller.loadProfile(),
                icon: const Icon(Icons.refresh_rounded),
              )),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          if (controller.isLoading.value &&
              controller.kitchenProfile.value == null) {
            return const ProfileShimmer();
          }

          final error = controller.errorMessage.value;
          final profile = controller.kitchenProfile.value;
          if (profile == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: AppEmptyState(
                  icon: error != null
                      ? Icons.error_outline_rounded
                      : Icons.storefront_outlined,
                  title: error != null
                      ? 'Could not load kitchen info'
                      : 'No kitchen info available',
                  message: error ?? 'Kitchen details are unavailable.',
                  action: AppButton(
                    label: 'Retry',
                    icon: Icons.refresh_rounded,
                    onPressed: controller.loadProfile,
                  ),
                ),
              ),
            );
          }

          final restaurant = profile.restaurant;

          return RefreshIndicator(
            onRefresh: controller.loadProfile,
            child: ContentContainer(
              maxWidth: AppSizes.imgXXl * 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KitchenInfoHeroCard(
                    profile: profile,
                    restaurant: restaurant,
                  ),
                  const SizedBox(height: AppSizes.sm + 2),
                  KitchenInfoStatsGrid(profile: profile),
                  const SizedBox(height: AppSizes.sm + 2),
                  TwoColumnLayout(
                    gap: AppSizes.sm + 2,
                    left: [
                      KitchenInfoOwnerCard(profile: profile),
                      KitchenInfoActivityCard(profile: profile),
                      KitchenInfoBankCard(profile: profile),
                      if (profile.modules.isNotEmpty)
                        KitchenInfoModulesCard(modules: profile.modules),
                    ],
                    right: [
                      if (restaurant != null) ...[
                        KitchenInfoContactCard(restaurant: restaurant),
                        KitchenInfoOrderSettingsCard(restaurant: restaurant),
                        KitchenInfoServicesCard(restaurant: restaurant),
                        if (restaurant.schedules.isNotEmpty)
                          KitchenInfoScheduleCard(
                            schedules: restaurant.sortedSchedules,
                          ),
                        KitchenInfoComplianceCard(restaurant: restaurant),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSizes.md),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
