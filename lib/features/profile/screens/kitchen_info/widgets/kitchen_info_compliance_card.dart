import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../models/kitchen_restaurant_info.dart';

class KitchenInfoComplianceCard extends StatelessWidget {
  const KitchenInfoComplianceCard({super.key, required this.restaurant});

  final KitchenRestaurantInfo restaurant;

  @override
  Widget build(BuildContext context) {
    final hasAny = restaurant.foodLicenceNo != null ||
        restaurant.gstNo != null ||
        restaurant.aadharNumber != null ||
        restaurant.gstCode != null;

    return AppSection(
      title: 'Compliance & Tax',
      icon: Icons.verified_user_outlined,
      child: hasAny
          ? Column(
              children: [
                if (restaurant.foodLicenceNo != null)
                  InfoRow(
                    label: 'Food Licence No.',
                    value: restaurant.foodLicenceNo!,
                    bold: true,
                  ),
                if (restaurant.gstNo != null)
                  InfoRow(
                    label: 'GST No.',
                    value: restaurant.gstNo!,
                    bold: true,
                  ),
                InfoRow(
                  label: 'GST Status',
                  valueWidget: AppStatusBadge(
                    label: restaurant.gstStatus ? 'Enabled' : 'Disabled',
                    color: restaurant.gstStatus
                        ? AppColors.success
                        : AppColors.textSecondary,
                  ),
                ),
                if (restaurant.gstCode != null)
                  InfoRow(
                    label: 'GST Code',
                    value: restaurant.gstCode!,
                  ),
                if (restaurant.aadharNumber != null)
                  InfoRow(
                    label: 'Aadhar No.',
                    value: restaurant.aadharNumber!,
                  ),
              ],
            )
          : Text(
              'No compliance details provided.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
    );
  }
}
