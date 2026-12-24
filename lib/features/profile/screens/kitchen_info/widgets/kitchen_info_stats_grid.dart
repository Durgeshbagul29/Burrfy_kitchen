import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import '../../../models/kitchen_profile_model.dart';

class KitchenInfoStatsGrid extends StatelessWidget {
  const KitchenInfoStatsGrid({super.key, required this.profile});

  final KitchenProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final items = <_StatTileData>[
      _StatTileData(
        label: 'Total Orders',
        value: profile.orderCount.toString(),
        icon: Icons.shopping_bag_outlined,
        color: AppColors.info,
      ),
      _StatTileData(
        label: 'Balance',
        value: PriceFormatter.format(profile.balance),
        icon: Icons.account_balance_wallet_outlined,
        color: AppColors.success,
      ),
      _StatTileData(
        label: 'Total Earning',
        value: PriceFormatter.format(profile.totalEarning),
        icon: Icons.trending_up_rounded,
        color: AppColors.primary,
      ),
      _StatTileData(
        label: 'Cash in Hand',
        value: PriceFormatter.format(profile.cashInHands),
        icon: Icons.payments_outlined,
        color: AppColors.warning,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossCount = constraints.maxWidth >= 680 ? 4 : 2;
        const spacing = AppSizes.sm + 2;
        final cardWidth =
            (constraints.maxWidth - spacing * (crossCount - 1)) / crossCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: cardWidth,
                child: AppCard(
                  padding: const EdgeInsets.all(AppSizes.sm + AppSizes.xs + 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: item.color.withValues(alpha: 0.12),
                          borderRadius:
                              BorderRadius.circular(AppSizes.cardRadiusSm),
                        ),
                        child: Icon(item.icon, color: item.color, size: 18),
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Text(
                        item.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _StatTileData {
  const _StatTileData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}
