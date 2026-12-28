import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import '../../controllers/profile_controller.dart';
import 'widgets/kitchen_status_card.dart';
import 'widgets/kyc_details_section.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/profile_quick_menu_section.dart';
import 'widgets/profile_shimmer.dart';
import 'widgets/shop_info_section.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const int _tabIndex = 3;

  late final ProfileController controller;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    controller = Get.find<ProfileController>();
    _scrollController = ScrollController();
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
    _scrollController.dispose();
    super.dispose();
  }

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
            controller: _scrollController,
            maxWidth: AppSizes.imgXXl * 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileHeaderCard(profile: p),
                const SizedBox(height: AppSizes.md),
                const KitchenStatusCard(),
                const SizedBox(height: AppSizes.md),
                TwoColumnLayout(
                  left: [
                    ShopInfoSection(profile: p),
                  ],
                  right: [
                    KycDetailsSection(profile: p),
                  ],
                ),
                const SizedBox(height: AppSizes.md),
                const ProfileQuickMenuSection(),
                const SizedBox(height: AppSizes.md),
                AppButton(
                  label: 'Log Out',
                  icon: Icons.logout_rounded,
                  type: AppButtonType.dangerOutlined,
                  expand: true,
                  isLoading: controller.isLoggingOut.value,
                  onPressed: controller.logout,
                ),
                const SizedBox(height: AppSizes.lg),
              ],
            ),
          ),
        );
      }),
    ),
    );
  }
}
