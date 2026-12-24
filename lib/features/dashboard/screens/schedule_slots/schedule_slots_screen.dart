import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/network/api_exceptions.dart';
import 'package:burrfy_kitchen/core/repositories/profile_repository.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_confirmation_dialog.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_loader.dart';
import 'package:burrfy_kitchen/core/widgets/app_snackbar.dart';
import 'package:burrfy_kitchen/features/profile/controllers/app_settings_controller.dart';
import 'package:burrfy_kitchen/features/profile/controllers/kitchen_profile_controller.dart';
import 'package:burrfy_kitchen/features/profile/models/kitchen_schedule.dart';
import 'package:burrfy_kitchen/features/profile/models/schedule_slot_request.dart';
import 'widgets/add_schedule_slot_section.dart';
import 'widgets/current_schedule_slots_section.dart';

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
      final list =
          profile.restaurant?.sortedSchedules ?? const <KitchenSchedule>[];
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
    final label =
        '${schedule.dayName} (${_formatDisplayRange(loc, schedule)})';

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
                        AddScheduleSlotSection(
                          days: _days,
                          selectedDay: _selectedDay,
                          openingTimeLabel: loc.formatTimeOfDay(_openingTime),
                          closingTimeLabel: loc.formatTimeOfDay(_closingTime),
                          busy: busy,
                          isAdding: _isAdding,
                          onDayChanged: (value) {
                            setState(() => _selectedDay = value);
                          },
                          onPickOpeningTime: () => _pickTime(isOpening: true),
                          onPickClosingTime: () => _pickTime(isOpening: false),
                          onAddSlot: _addSlot,
                        ),
                        const SizedBox(height: AppSizes.md),
                        CurrentScheduleSlotsSection(
                          totalCount: _schedules.length,
                          groupedSchedules: grouped,
                          todayIso: todayIso,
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
              ),
      ),
    );
  }
}
