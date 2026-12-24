import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import '../../../models/kitchen_profile_model.dart';

class KitchenInfoActivityCard extends StatelessWidget {
  const KitchenInfoActivityCard({super.key, required this.profile});

  final KitchenProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headerStyle = theme.textTheme.labelMedium?.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w700,
    );

    return AppSection(
      title: 'Activity Summary',
      icon: Icons.analytics_outlined,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(flex: 2, child: Text('Period', style: headerStyle)),
              Expanded(
                child: Text(
                  'Orders',
                  textAlign: TextAlign.center,
                  style: headerStyle,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Earnings',
                  textAlign: TextAlign.right,
                  style: headerStyle,
                ),
              ),
            ],
          ),
          const Divider(height: AppSizes.md),
          _BreakdownRow(
            period: 'Today',
            orders: profile.todaysOrderCount.toString(),
            earning: PriceFormatter.format(profile.todaysEarning),
          ),
          const SizedBox(height: AppSizes.sm),
          _BreakdownRow(
            period: 'This Week',
            orders: profile.thisWeekOrderCount.toString(),
            earning: PriceFormatter.format(profile.thisWeekEarning),
          ),
          const SizedBox(height: AppSizes.sm),
          _BreakdownRow(
            period: 'This Month',
            orders: profile.thisMonthOrderCount.toString(),
            earning: PriceFormatter.format(profile.thisMonthEarning),
          ),
          const Divider(height: AppSizes.md),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  'Lifetime',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  profile.orderCount.toString(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.info,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  PriceFormatter.format(profile.totalEarning),
                  textAlign: TextAlign.right,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.period,
    required this.orders,
    required this.earning,
  });

  final String period;
  final String orders;
  final String earning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            period,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            orders,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            earning,
            textAlign: TextAlign.right,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
