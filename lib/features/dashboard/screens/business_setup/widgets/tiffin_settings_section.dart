import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';

class TiffinSettingsSection extends StatelessWidget {
  const TiffinSettingsSection({
    super.key,
    required this.cancelDaysCtrl,
    required this.tiffinOffDay,
    required this.dayNames,
    required this.isSaving,
    required this.onOffDayChanged,
    required this.onSave,
  });

  final TextEditingController cancelDaysCtrl;
  final int? tiffinOffDay;
  final Map<int, String> dayNames;
  final bool isSaving;
  final ValueChanged<int?> onOffDayChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppSection(
      title: 'Tiffin Settings',
      icon: Icons.lunch_dining_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: cancelDaysCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Cancel Days in Advance (0–365)',
              prefixIcon: Icon(Icons.event_busy_rounded, size: 18),
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          DropdownButtonFormField<int>(
            initialValue: tiffinOffDay,
            decoration: const InputDecoration(
              labelText: 'Tiffin Weekly Off Day',
              prefixIcon: Icon(Icons.calendar_today_rounded, size: 18),
            ),
            items: [
              const DropdownMenuItem<int>(
                value: null,
                child: Text('No off day (delivers all 7 days)'),
              ),
              for (final entry in dayNames.entries)
                DropdownMenuItem<int>(
                  value: entry.key,
                  child: Text(entry.value),
                ),
            ],
            onChanged: isSaving ? null : onOffDayChanged,
          ),
          const SizedBox(height: AppSizes.sm),
          Container(
            padding: const EdgeInsets.all(AppSizes.sm),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.warning,
                ),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: Text(
                    'Changing your tiffin off day applies to the delivery sheet and new subscriptions, pauses, and cancellations. Existing subscription end dates are not automatically recalculated.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.md),
          AppButton(
            label: 'Save Tiffin Settings',
            icon: Icons.save_rounded,
            expand: true,
            isLoading: isSaving,
            onPressed: onSave,
          ),
        ],
      ),
    );
  }
}
