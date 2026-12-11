import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import '../../../core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../controllers/profile_controller.dart';
import '../models/restaurant_profile.dart';
import '../widgets/image_picker_sheet.dart';
import '../widgets/profile_visuals.dart';
import '../widgets/account_settings_card.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) return const AppLoader();
      final p = controller.profile.value;
      return ContentContainer(
        maxWidth: 1000,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _HeaderCard(profile: p, controller: controller),
            const SizedBox(height: 16),
            TwoColumnLayout(
              left: [
                AppSection(
                  title: 'Restaurant Information',
                  icon: Icons.storefront_rounded,
                  child: Column(children: [
                    InfoRow(label: 'Restaurant ID', value: p.id),
                    InfoRow(label: 'Owner', value: p.ownerName),
                    InfoRow(label: 'Contact', value: p.phone),
                    InfoRow(label: 'Email', value: p.email),
                    InfoRow(label: 'Address', value: p.address),
                  ]),
                ),
                AppSection(
                  title: 'Operating Hours',
                  icon: Icons.schedule_rounded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InfoRow(
                          label: 'Hours',
                          value:
                              '${DateFormatter.timeOfDay(p.openTime)} – ${DateFormatter.timeOfDay(p.closeTime)}'),
                      InfoRow(
                          label: 'Avg. preparation',
                          value: '${p.avgPrepMinutes} minutes'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var d = 1; d <= 7; d++)
                            AppStatusBadge(
                              label: RestaurantProfile.dayLabels[d - 1],
                              color: p.workingDays.contains(d)
                                  ? AppColors.success
                                  : AppColors.textSecondary,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              right: const [AccountSettingsCard()],
            ),
          ],
        ),
      );
    });
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.profile, required this.controller});

  final RestaurantProfile profile;
  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border.all(color: theme.dividerColor),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CoverBanner(variant: profile.coverVariant),
                Positioned(
                  right: 12,
                  top: 12,
                  child: FilledButton.tonalIcon(
                    onPressed: () async {
                      if (await ImagePickerSheet.show(context, 'Change cover image')) {
                        controller.cycleCover(coverGradients.length);
                      }
                    },
                    icon: const Icon(Icons.photo_camera_outlined, size: 18),
                    label: const Text('Cover'),
                  ),
                ),
                Positioned(
                  left: 20,
                  bottom: -42,
                  child: Stack(
                    children: [
                      LogoAvatar(variant: profile.logoVariant),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: InkWell(
                          onTap: () async {
                            if (await ImagePickerSheet.show(context, 'Change logo')) {
                              controller.cycleLogo(logoColors.length);
                            }
                          },
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: AppColors.primary,
                            child: const Icon(Icons.edit_rounded,
                                size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(profile.name,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  Text('ID: ${profile.id} · Owner: ${profile.ownerName}',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.only(left: 14),
                        decoration: BoxDecoration(
                          color: (profile.isOpen ? AppColors.success : AppColors.error)
                              .withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(profile.isOpen ? 'Open for orders' : 'Closed',
                                style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: profile.isOpen
                                        ? AppColors.success
                                        : AppColors.error)),
                            Switch(value: profile.isOpen, onChanged: controller.setOpen),
                          ],
                        ),
                      ),
                      AppButton(
                        label: 'Edit Profile',
                        icon: Icons.edit_outlined,
                        compact: true,
                        onPressed: () => Get.toNamed(Routes.editProfile),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
