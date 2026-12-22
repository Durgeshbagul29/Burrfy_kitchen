import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import '../../../models/restaurant_profile.dart';
import '../../profile/widgets/profile_visuals.dart';

class EditShopBrandingSection extends StatelessWidget {
  const EditShopBrandingSection({super.key, required this.profile});

  final RestaurantProfile profile;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Shop Branding',
      icon: Icons.image_outlined,
      child: Row(
        children: [
          LogoAvatar(
            variant: profile.logoVariant,
            imageUrl: profile.logoUrl,
            size: AppSizes.xl * 2,
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Text(
              profile.name,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
