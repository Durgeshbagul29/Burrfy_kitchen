import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import '../../../controllers/profile_controller.dart';
import '../../../models/restaurant_profile.dart';
import '../../../widgets/profile_visuals.dart';

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({super.key, required this.profile});

  final RestaurantProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border.all(color: theme.dividerColor),
          borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CoverBanner(
                  variant: profile.coverVariant,
                  imageUrl: profile.coverPhotoUrl,
                ),
                Positioned(
                  left: AppSizes.md + AppSizes.xs,
                  bottom: -(AppSizes.imgMd + AppSizes.sm) / 2,
                  child: LogoAvatar(
                    variant: profile.logoVariant,
                    imageUrl: profile.logoUrl,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.md + AppSizes.xs,
                AppSizes.imgSm + AppSizes.xs,
                AppSizes.md + AppSizes.xs,
                AppSizes.md + AppSizes.xs,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Text(
                          'Shop ID: ${profile.id}',
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  AppButton(
                    label: 'Edit Profile',
                    icon: Icons.edit_outlined,
                    compact: true,
                    onPressed: Get.find<ProfileController>().openEditProfile,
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
