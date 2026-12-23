import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_loader.dart';
import '../../../controllers/dashboard_controller.dart';
import 'earnings_bar.dart';
import 'earnings_legend_dot.dart';
import 'earnings_summary_pill.dart';

class EarningsChartSection extends StatefulWidget {
  const EarningsChartSection({super.key});

  @override
  State<EarningsChartSection> createState() => _EarningsChartSectionState();
}

class _EarningsChartSectionState extends State<EarningsChartSection> {
  static const _monthLabels = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  int? _selectedMonthIndex;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DashboardController>();
    final theme = Theme.of(context);

    return AppSection(
      title: 'Earnings & Commission',
      icon: Icons.bar_chart_rounded,
      trailing: Obx(() {
        final selected = controller.selectedYear.value;
        final years = controller.availableYears;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
          decoration: BoxDecoration(
            border: Border.all(color: theme.dividerColor),
            borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: years.contains(selected) ? selected : years.first,
              isDense: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
              items: [
                for (final y in years)
                  DropdownMenuItem<int>(
                    value: y,
                    child: Text(
                      '$y',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
              onChanged: (y) {
                if (y != null) {
                  setState(() => _selectedMonthIndex = null);
                  controller.changeYear(y);
                }
              },
            ),
          ),
        );
      }),
      child: Obx(() {
        if (controller.isEarningsLoading.value) {
          return const SizedBox(
            height: 220,
            child: AppLoader(),
          );
        }

        final earningsErr = controller.earningsError.value;
        if (earningsErr != null) {
          return AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load earnings',
            message: earningsErr,
            action: AppButton(
              label: 'Retry',
              icon: Icons.refresh_rounded,
              onPressed: () =>
                  controller.loadDashboard(year: controller.selectedYear.value),
            ),
          );
        }

        final data = controller.earnings.value;
        final monthlyEarnings = data.monthlyEarnings.length == 12
            ? data.monthlyEarnings
            : List<double>.filled(12, 0);
        final monthlyCommissions = data.monthlyCommissions.length == 12
            ? data.monthlyCommissions
            : List<double>.filled(12, 0);

        final maxVal = math.max(
          monthlyEarnings.fold<double>(0, math.max),
          monthlyCommissions.fold<double>(0, math.max),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSizes.sm,
              runSpacing: AppSizes.sm,
              children: [
                EarningsSummaryPill(
                  label: 'Total Earning (${data.year})',
                  value: PriceFormatter.format(data.totalEarning),
                  color: AppColors.primary,
                ),
                EarningsSummaryPill(
                  label: 'Total Commission',
                  value: PriceFormatter.format(data.totalCommission),
                  color: AppColors.warning,
                ),
                EarningsSummaryPill(
                  label: 'Monthly Summary',
                  value: PriceFormatter.format(data.periodSummary.monthlyEarning),
                  color: AppColors.success,
                ),
                EarningsSummaryPill(
                  label: 'Weekly',
                  value: PriceFormatter.format(data.periodSummary.weeklyEarning),
                  color: AppColors.info,
                ),
                EarningsSummaryPill(
                  label: 'Today',
                  value: PriceFormatter.format(data.periodSummary.dailyEarning),
                  color: AppColors.secondary,
                ),
              ],
            ),
            const SizedBox(height: AppSizes.md),
            if (maxVal <= 0)
              AppEmptyState(
                icon: Icons.insert_chart_outlined_rounded,
                title: 'No earnings recorded for ${data.year}',
                message: 'Select another year or check back after new orders.',
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      EarningsLegendDot(
                        color: AppColors.primary,
                        label: 'Earning',
                      ),
                      SizedBox(width: AppSizes.md),
                      EarningsLegendDot(
                        color: AppColors.warning,
                        label: 'Commission',
                      ),
                    ],
                  ),
                  if (_selectedMonthIndex != null)
                    Text(
                      '${_monthLabels[_selectedMonthIndex!]}: '
                      '${PriceFormatter.format(monthlyEarnings[_selectedMonthIndex!])} '
                      '(Comm: ${PriceFormatter.format(monthlyCommissions[_selectedMonthIndex!])})',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSizes.sm),
              SizedBox(
                height: 185,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(12, (i) {
                    final earning = monthlyEarnings[i];
                    final commission = monthlyCommissions[i];
                    final eRatio = maxVal > 0 ? (earning / maxVal) : 0.0;
                    final cRatio = maxVal > 0 ? (commission / maxVal) : 0.0;
                    final isSelected = _selectedMonthIndex == i;

                    return Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppSizes.xs),
                        onTap: () => setState(() {
                          _selectedMonthIndex = isSelected ? null : i;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: isSelected
                              ? BoxDecoration(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.08),
                                  borderRadius:
                                      BorderRadius.circular(AppSizes.xs),
                                )
                              : null,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      EarningsBar(
                                        ratio: eRatio,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 2),
                                      EarningsBar(
                                        ratio: cRatio,
                                        color: AppColors.warning,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _monthLabels[i],
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ],
        );
      }),
    );
  }
}
