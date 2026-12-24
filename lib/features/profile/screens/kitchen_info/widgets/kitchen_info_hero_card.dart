import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../models/kitchen_profile_model.dart';
import '../../../models/kitchen_restaurant_info.dart';
import '../../profile/widgets/profile_visuals.dart';

class KitchenInfoHeroCard extends StatelessWidget {
  const KitchenInfoHeroCard({
    super.key,
    required this.profile,
    required this.restaurant,
  });

  final KitchenProfileModel profile;
  final KitchenRestaurantInfo? restaurant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = restaurant?.name.isNotEmpty == true
        ? restaurant!.name
        : profile.fullName;
    final coverUrl = restaurant?.coverPhotoUrl ?? profile.coverPhotoUrl;
    final logoUrl = restaurant?.logoUrl ?? profile.avatarUrl;
    final isOpen = restaurant?.active ?? false;
    final isActive = restaurant?.isAccountActive ?? profile.isActive;
    final avgRating = restaurant?.avgRating ?? 0;
    final ratingCount = restaurant?.ratingCount ?? 0;
    final ratingText = avgRating % 1 == 0
        ? avgRating.toInt().toString()
        : avgRating.toStringAsFixed(1);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border.all(color: theme.dividerColor),
          borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CoverBanner(
                  variant: 0,
                  imageUrl: coverUrl,
                  aspectRatio: 2.5 / 1,
                ),
                Positioned(
                  left: AppSizes.md + AppSizes.xs,
                  bottom: -(AppSizes.imgMd + AppSizes.sm) / 2,
                  child: LogoAvatar(
                    variant: 0,
                    imageUrl: logoUrl,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (restaurant?.zoneName != null) ...[
                    const SizedBox(height: AppSizes.xs),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            restaurant!.zoneName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSizes.sm + 2),
                  Wrap(
                    spacing: AppSizes.sm,
                    runSpacing: AppSizes.xs + 2,
                    children: [
                      if (restaurant != null)
                        AppStatusBadge(
                          label: isOpen ? 'Open Now' : 'Closed',
                          color: isOpen ? AppColors.success : AppColors.error,
                          icon: isOpen
                              ? Icons.storefront_rounded
                              : Icons.do_not_disturb_on_outlined,
                        ),
                      AppStatusBadge(
                        label: isActive ? 'Active' : 'Inactive',
                        color: isActive ? AppColors.info : AppColors.warning,
                        icon: isActive
                            ? Icons.verified_outlined
                            : Icons.pause_circle_outline_rounded,
                      ),
                      AppStatusBadge(
                        label: profile.displayRole,
                        color: AppColors.primary,
                        icon: Icons.badge_outlined,
                      ),
                      if (ratingCount > 0 || avgRating > 0)
                        AppStatusBadge(
                          label: '$ratingText ($ratingCount)',
                          color: AppColors.warning,
                          icon: Icons.star_rounded,
                        ),
                      if (profile.memberSinceDays > 0)
                        AppStatusBadge(
                          label: '${profile.memberSinceDays} days',
                          color: AppColors.secondary,
                          icon: Icons.calendar_today_rounded,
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
