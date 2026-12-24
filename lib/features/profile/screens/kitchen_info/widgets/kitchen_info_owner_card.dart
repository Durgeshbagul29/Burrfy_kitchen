import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../models/kitchen_profile_model.dart';
import '../../profile/widgets/profile_visuals.dart';

class KitchenInfoOwnerCard extends StatelessWidget {
  const KitchenInfoOwnerCard({super.key, required this.profile});

  final KitchenProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFmt = DateFormat('dd MMM yyyy');

    return AppSection(
      title: 'Owner Details',
      icon: Icons.person_outline_rounded,
      child: Column(
        children: [
          Row(
            children: [
              LogoAvatar(
                variant: 2,
                imageUrl: profile.avatarUrl,
                size: 48,
              ),
              const SizedBox(width: AppSizes.sm + AppSizes.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profile.displayRole,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              AppStatusBadge(
                label: profile.isActive ? 'Active' : 'Inactive',
                color: profile.isActive ? AppColors.success : AppColors.error,
              ),
            ],
          ),
          const Divider(height: AppSizes.md),
          InfoRow(
            label: 'First Name',
            value: profile.firstName.isEmpty ? '-' : profile.firstName,
          ),
          InfoRow(
            label: 'Last Name',
            value: profile.lastName.isEmpty ? '-' : profile.lastName,
          ),
          InfoRow(
            label: 'Phone',
            value: profile.phone.isEmpty ? '-' : profile.phone,
          ),
          InfoRow(
            label: 'Email',
            value: profile.email.isEmpty ? '-' : profile.email,
          ),
          if (profile.createdAt != null)
            InfoRow(
              label: 'Joined On',
              value: dateFmt.format(profile.createdAt!.toLocal()),
            ),
          if (profile.updatedAt != null)
            InfoRow(
              label: 'Last Updated',
              value: dateFmt.format(profile.updatedAt!.toLocal()),
            ),
        ],
      ),
    );
  }
}
