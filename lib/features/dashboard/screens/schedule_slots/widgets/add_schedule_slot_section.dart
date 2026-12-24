import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'time_picker_field.dart';

class AddScheduleSlotSection extends StatelessWidget {
  const AddScheduleSlotSection({
    super.key,
    required this.days,
    required this.selectedDay,
    required this.openingTimeLabel,
    required this.closingTimeLabel,
    required this.busy,
    required this.isAdding,
    required this.onDayChanged,
    required this.onPickOpeningTime,
    required this.onPickClosingTime,
    required this.onAddSlot,
  });

  final Map<int, String> days;
  final int selectedDay;
  final String openingTimeLabel;
  final String closingTimeLabel;
  final bool busy;
  final bool isAdding;
  final ValueChanged<int> onDayChanged;
  final VoidCallback onPickOpeningTime;
  final VoidCallback onPickClosingTime;
  final VoidCallback onAddSlot;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Add Schedule Slot',
      icon: Icons.add_alarm_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<int>(
            initialValue: selectedDay,
            decoration: const InputDecoration(
              labelText: 'Day',
              prefixIcon: Icon(Icons.calendar_today_rounded, size: 18),
            ),
            items: [
              for (final entry in days.entries)
                DropdownMenuItem<int>(
                  value: entry.key,
                  child: Text(entry.value),
                ),
            ],
            onChanged: busy
                ? null
                : (value) {
                    if (value != null) {
                      onDayChanged(value);
                    }
                  },
          ),
          const SizedBox(height: AppSizes.sm),
          Row(
            children: [
              Expanded(
                child: TimePickerField(
                  label: 'Opening Time',
                  value: openingTimeLabel,
                  enabled: !busy,
                  onTap: onPickOpeningTime,
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: TimePickerField(
                  label: 'Closing Time',
                  value: closingTimeLabel,
                  enabled: !busy,
                  onTap: onPickClosingTime,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          AppButton(
            label: 'Add Schedule Slot',
            icon: Icons.add_rounded,
            expand: true,
            isLoading: isAdding,
            onPressed: busy ? null : onAddSlot,
          ),
        ],
      ),
    );
  }
}
