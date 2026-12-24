import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import '../../controllers/profile_controller.dart';
import 'widgets/kyc_details_section.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/profile_quick_menu_section.dart';
import 'widgets/profile_shimmer.dart';
import 'widgets/shop_info_section.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Obx(() {
        if (controller.isLoading.value && controller.profile.value == null) {
          return const ProfileShimmer();
        }
        final error = controller.errorMessage.value;
        final p = controller.profile.value;
        if (p == null) {
          return AppEmptyState(
            icon: error != null
                ? Icons.error_outline_rounded
                : Icons.storefront_outlined,
            title: error != null ? 'Could not load profile' : 'No profile data',
            message: error ?? 'Shop profile information is unavailable.',
            action: AppButton(
              label: 'Retry',
              icon: Icons.refresh_rounded,
              onPressed: controller.load,
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: controller.load,
          child: ContentContainer(
            maxWidth: AppSizes.imgXXl * 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileHeaderCard(profile: p),
                const SizedBox(height: AppSizes.md),
                const ProfileQuickMenuSection(),
                const SizedBox(height: AppSizes.md),
                TwoColumnLayout(
                  left: [
                    ShopInfoSection(profile: p),
                    AppSection(
                      title: 'Tiffin Plans',
                      icon: Icons.lunch_dining_rounded,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Create, edit, and manage your kitchen tiffin plans and pause rules.',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: AppSizes.sm + AppSizes.xs),
                          AppButton(
                            label: 'Manage Tiffin Plans',
                            icon: Icons.restaurant_menu_rounded,
                            onPressed: () => Get.toNamed(Routes.tiffinPlans),
                          ),
                        ],
                      ),
                    ),
                    AppSection(
                      title: 'Menu',
                      icon: Icons.menu_book_rounded,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Manage dishes, categories, add-ons, availability, and food reviews.',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: AppSizes.sm + AppSizes.xs),
                          AppButton(
                            label: 'Manage Menu',
                            icon: Icons.fastfood_rounded,
                            onPressed: () => Get.toNamed(Routes.menu),
                          ),
                        ],
                      ),
                    ),
                  ],
                  right: [
                    KycDetailsSection(profile: p),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    ),
    );
  }
}
