import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/network/api_exceptions.dart';
import 'package:burrfy_kitchen/core/repositories/profile_repository.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_confirmation_dialog.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_loader.dart';
import 'package:burrfy_kitchen/core/widgets/app_snackbar.dart';
import 'package:burrfy_kitchen/features/profile/controllers/app_settings_controller.dart';
import 'package:burrfy_kitchen/features/profile/controllers/kitchen_profile_controller.dart';
import 'package:burrfy_kitchen/features/profile/models/kitchen_schedule.dart';
import 'package:burrfy_kitchen/features/profile/models/schedule_slot_request.dart';

class ScheduleSlotsScreen extends StatefulWidget {
  const ScheduleSlotsScreen({super.key});

  @override
  State<ScheduleSlotsScreen> createState() => _ScheduleSlotsScreenState();
}

class _ScheduleSlotsScreenState extends State<ScheduleSlotsScreen> {
  final _repo = Get.find<ProfileRepository>();

  // API day index: 0 = Sunday, 1 = Monday ... 6 = Saturday.
  static const _days = <int, String>{
    1: 'Monday',
    2: 'Tuesday',
    3: 'Wednesday',
    4: 'Thursday',
    5: 'Friday',
    6: 'Saturday',
    0: 'Sunday',
  };

  int _selectedDay = 1;
  TimeOfDay _openingTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _closingTime = const TimeOfDay(hour: 22, minute: 0);

  List<KitchenSchedule> _schedules = const <KitchenSchedule>[];

  bool _isLoading = false;
  bool _hasLoaded = false;
  bool _isAdding = false;
  int? _removingId;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  String _formatApiTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _formatDisplayRange(
    MaterialLocalizations loc,
    KitchenSchedule schedule,
  ) {
    return '${loc.formatTimeOfDay(schedule.openingTime)} – ${loc.formatTimeOfDay(schedule.closingTime)}';
  }

  int _toMinutes(TimeOfDay t) => t.hour * 60 + t.minute;

  /// Groups schedules by ISO weekday (1 = Mon ... 7 = Sun), with each day's
  /// slots sorted chronologically by opening time.
  List<MapEntry<int, List<KitchenSchedule>>> get _groupedSchedules {
    final map = <int, List<KitchenSchedule>>{};
    for (final slot in _schedules) {
      map.putIfAbsent(slot.isoDay, () => <KitchenSchedule>[]).add(slot);
    }
    final entries = map.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    for (final entry in entries) {
      entry.value.sort(
        (a, b) => _toMinutes(a.openingTime).compareTo(_toMinutes(b.openingTime)),
      );
    }
    return entries;
  }

  Future<void> _loadSchedules({bool silent = false}) async {
    if (_isLoading && !silent) return;
    setState(() {
      if (!silent) _isLoading = true;
      _errorMessage = null;
    });
    try {
      final profile = await _repo.fetchKitchenProfile();
      final list = profile.restaurant?.sortedSchedules ?? const <KitchenSchedule>[];
      if (Get.isRegistered<KitchenProfileController>()) {
        Get.find<KitchenProfileController>().kitchenProfile.value = profile;
      }
      if (Get.isRegistered<AppSettingsController>()) {
        Get.find<AppSettingsController>().kitchenProfile.value = profile;
      }
      if (!mounted) return;
      setState(() {
        _schedules = list;
        _hasLoaded = true;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Could not load schedule slots.');
    } finally {
      if (mounted && !silent) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pickTime({required bool isOpening}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isOpening ? _openingTime : _closingTime,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isOpening) {
        _openingTime = picked;
      } else {
        _closingTime = picked;
      }
    });
  }

  Future<void> _addSlot() async {
    if (_toMinutes(_closingTime) <= _toMinutes(_openingTime)) {
      AppSnackbar.error(
        'Invalid Time Range',
        'Closing time must be later than opening time.',
      );
      return;
    }

    setState(() => _isAdding = true);
    try {
      await _repo.addScheduleSlot(
        ScheduleSlotRequest(
          day: _selectedDay,
          openingTime: _formatApiTime(_openingTime),
          closingTime: _formatApiTime(_closingTime),
        ),
      );
      await _loadSchedules(silent: true);
      AppSnackbar.success('Schedule Added', 'New schedule slot saved.');
    } on ApiException catch (e) {
      AppSnackbar.error('Add Failed', e.message);
    } catch (_) {
      AppSnackbar.error('Add Failed', 'Could not add schedule slot.');
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  Future<void> _removeSlot(KitchenSchedule schedule) async {
    final id = schedule.id;
    if (id == null) {
      AppSnackbar.error(
        'Cannot Remove',
        'This schedule slot does not have a valid ID.',
      );
      return;
    }

    final loc = MaterialLocalizations.of(context);
    final label = '${schedule.dayName} (${_formatDisplayRange(loc, schedule)})';

    final confirmed = await AppConfirmationDialog.show(
      title: 'Remove schedule slot?',
      message: 'Delete $label from your kitchen schedule?',
      confirmText: 'Remove',
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!confirmed || !mounted) return;

    setState(() => _removingId = id);
    try {
      await _repo.removeScheduleSlot(id);
      await _loadSchedules(silent: true);
      AppSnackbar.success('Removed', 'Schedule slot removed.');
    } on ApiException catch (e) {
      AppSnackbar.error('Remove Failed', e.message);
    } catch (_) {
      AppSnackbar.error('Remove Failed', 'Could not remove schedule slot.');
    } finally {
      if (mounted) setState(() => _removingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final todayIso = DateTime.now().weekday;
    final grouped = _groupedSchedules;
    final busy = _isAdding || _removingId != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule Slots'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading || busy ? null : () => _loadSchedules(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _isLoading && !_hasLoaded
            ? const Center(child: AppLoader())
            : RefreshIndicator(
                onRefresh: () => _loadSchedules(),
                child: ContentContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_errorMessage != null && !_hasLoaded)
                        AppEmptyState(
                          icon: Icons.error_outline_rounded,
                          title: 'Could not load schedules',
                          message: _errorMessage!,
                          action: AppButton(
                            label: 'Retry',
                            icon: Icons.refresh_rounded,
                            onPressed: _loadSchedules,
                          ),
                        )
                      else ...[
                        // 1. Add schedule slot
                        AppSection(
                          title: 'Add Schedule Slot',
                          icon: Icons.add_alarm_rounded,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              DropdownButtonFormField<int>(
                                initialValue: _selectedDay,
                                decoration: const InputDecoration(
                                  labelText: 'Day',
                                  prefixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                                ),
                                items: [
                                  for (final entry in _days.entries)
                                    DropdownMenuItem<int>(
                                      value: entry.key,
                                      child: Text(entry.value),
                                    ),
                                ],
                                onChanged: busy
                                    ? null
                                    : (value) {
                                        if (value != null) {
                                          setState(() => _selectedDay = value);
                                        }
                                      },
                              ),
                              const SizedBox(height: AppSizes.sm),
                              Row(
                                children: [
                                  Expanded(
                                    child: _TimePickerField(
                                      label: 'Opening Time',
                                      value: loc.formatTimeOfDay(_openingTime),
                                      enabled: !busy,
                                      onTap: () => _pickTime(isOpening: true),
                                    ),
                                  ),
                                  const SizedBox(width: AppSizes.sm),
                                  Expanded(
                                    child: _TimePickerField(
                                      label: 'Closing Time',
                                      value: loc.formatTimeOfDay(_closingTime),
                                      enabled: !busy,
                                      onTap: () => _pickTime(isOpening: false),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.md),
                              AppButton(
                                label: 'Add Schedule Slot',
                                icon: Icons.add_rounded,
                                expand: true,
                                isLoading: _isAdding,
                                onPressed: busy ? null : _addSlot,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSizes.md),

                        // 2. Current schedules grouped by day (one row per day)
                        AppSection(
                          title: 'Current Schedule Slots',
                          icon: Icons.access_time_rounded,
                          trailing: Text(
                            '${_schedules.length} total',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: grouped.isEmpty
                              ? const AppEmptyState(
                                  icon: Icons.calendar_today_outlined,
                                  title: 'No schedule slots yet',
                                  message:
                                      'Your kitchen opening hours will appear here once added.',
                                )
                              : Column(
                                  children: [
                                    for (var i = 0; i < grouped.length; i++) ...[
                                      if (i > 0)
                                        Divider(
                                          height: AppSizes.md,
                                          color: theme.dividerColor,
                                        ),
                                      _DayScheduleRow(
                                        dayName: grouped[i].value.first.dayName,
                                        slots: grouped[i].value,
                                        isToday: grouped[i].key == todayIso,
                                        removingId: _removingId,
                                        busy: busy,
                                        formatRange: (slot) =>
                                            _formatDisplayRange(loc, slot),
                                        onRemove: _removeSlot,
                                      ),
                                    ],
                                  ],
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _TimePickerField extends StatelessWidget {
  const _TimePickerField({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(AppSizes.inputFieldRadius),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.access_time_rounded, size: 18),
        ),
        child: Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _DayScheduleRow extends StatelessWidget {
  const _DayScheduleRow({
    required this.dayName,
    required this.slots,
    required this.isToday,
    required this.removingId,
    required this.busy,
    required this.formatRange,
    required this.onRemove,
  });

  final String dayName;
  final List<KitchenSchedule> slots;
  final bool isToday;
  final int? removingId;
  final bool busy;
  final String Function(KitchenSchedule slot) formatRange;
  final ValueChanged<KitchenSchedule> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.sm,
      ),
      decoration: isToday
          ? BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dayName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
                      color: isToday ? AppColors.primaryDark : null,
                    ),
                  ),
                  if (isToday) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        'Today',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < slots.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSizes.xs + 2),
                  _SlotChipRow(
                    timeRange: formatRange(slots[i]),
                    isToday: isToday,
                    canRemove: slots[i].id != null,
                    isRemoving: removingId != null && removingId == slots[i].id,
                    onRemove: busy || slots[i].id == null
                        ? null
                        : () => onRemove(slots[i]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SlotChipRow extends StatelessWidget {
  const _SlotChipRow({
    required this.timeRange,
    required this.isToday,
    required this.canRemove,
    required this.isRemoving,
    this.onRemove,
  });

  final String timeRange;
  final bool isToday;
  final bool canRemove;
  final bool isRemoving;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.only(
        left: AppSizes.sm + 2,
        right: AppSizes.xs,
        top: AppSizes.xs,
        bottom: AppSizes.xs,
      ),
      decoration: BoxDecoration(
        color: isToday
            ? Colors.white.withValues(alpha: 0.75)
            : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
        border: Border.all(
          color: isToday
              ? AppColors.primary.withValues(alpha: 0.25)
              : theme.dividerColor.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.schedule_rounded,
            size: 14,
            color: isToday ? AppColors.primaryDark : AppColors.textSecondary,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              timeRange,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: isToday ? AppColors.primaryDark : null,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (canRemove)
            Material(
              color: AppColors.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusXs),
              child: InkWell(
                onTap: isRemoving ? null : onRemove,
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusXs),
                child: SizedBox(
                  width: 30,
                  height: 30,
                  child: Center(
                    child: isRemoving
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.error,
                            ),
                          )
                        : const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.error,
                            size: 17,
                          ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
