import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/network/api_exceptions.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_snackbar.dart';
import 'package:burrfy_kitchen/features/profile/models/profile_api_models.dart';
import 'package:burrfy_kitchen/features/profile/repositories/profile_repository.dart';

class ScheduleSlotsSheet extends StatefulWidget {
  const ScheduleSlotsSheet({super.key});

  @override
  State<ScheduleSlotsSheet> createState() => _ScheduleSlotsSheetState();
}

class _ScheduleSlotsSheetState extends State<ScheduleSlotsSheet> {
  final _repo = Get.find<ProfileRepository>();
  int _day = 1;
  final _openCtrl = TextEditingController(text: '09:00');
  final _closeCtrl = TextEditingController(text: '22:00');
  final _deleteIdCtrl = TextEditingController();
  bool _saving = false;

  static const _days = {
    1: 'Monday',
    2: 'Tuesday',
    3: 'Wednesday',
    4: 'Thursday',
    5: 'Friday',
    6: 'Saturday',
    7: 'Sunday',
  };

  @override
  void dispose() {
    _openCtrl.dispose();
    _closeCtrl.dispose();
    _deleteIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _addSlot() async {
    setState(() => _saving = true);
    try {
      await _repo.addScheduleSlot(
        ScheduleSlotRequest(
          day: _day,
          openingTime: _openCtrl.text.trim(),
          closingTime: _closeCtrl.text.trim(),
        ),
      );
      if (mounted) Navigator.of(context).pop();
      AppSnackbar.success('Schedule Added', 'New schedule slot saved.');
    } on ApiException catch (e) {
      AppSnackbar.error('Add Failed', e.message);
    } catch (_) {
      AppSnackbar.error('Add Failed', 'Could not add schedule slot.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _removeSlot() async {
    final id = int.tryParse(_deleteIdCtrl.text.trim());
    if (id == null) {
      AppSnackbar.error('Invalid ID', 'Enter a valid schedule slot ID.');
      return;
    }
    setState(() => _saving = true);
    try {
      await _repo.removeScheduleSlot(id);
      if (mounted) Navigator.of(context).pop();
      AppSnackbar.success('Removed', 'Schedule slot #$id removed.');
    } on ApiException catch (e) {
      AppSnackbar.error('Remove Failed', e.message);
    } catch (_) {
      AppSnackbar.error('Remove Failed', 'Could not remove schedule slot.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSizes.md,
          right: AppSizes.md,
          top: AppSizes.sm,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSizes.md,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Schedule Slots',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),
              DropdownButtonFormField<int>(
                initialValue: _day,
                decoration: const InputDecoration(labelText: 'Day'),
                items: [
                  for (final e in _days.entries)
                    DropdownMenuItem<int>(value: e.key, child: Text(e.value)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _day = v);
                },
              ),
              const SizedBox(height: AppSizes.sm),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _openCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Opening (HH:mm)'),
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: TextField(
                      controller: _closeCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Closing (HH:mm)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),
              AppButton(
                label: 'Add Schedule Slot',
                isLoading: _saving,
                onPressed: _addSlot,
              ),
              const Divider(height: AppSizes.xl),
              TextField(
                controller: _deleteIdCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Schedule Slot ID to Remove',
                ),
              ),
              const SizedBox(height: AppSizes.sm),
              AppButton(
                label: 'Remove Schedule Slot',
                type: AppButtonType.outlined,
                isLoading: _saving,
                onPressed: _removeSlot,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
