import 'package:flutter/material.dart';

class KitchenSchedule {
  const KitchenSchedule({
    this.id,
    required this.day,
    required this.openingTime,
    required this.closingTime,
  });

  final int? id;

  /// API day index: 0 = Sunday, 1 = Monday ... 6 = Saturday.
  final int day;
  final TimeOfDay openingTime;
  final TimeOfDay closingTime;

  /// ISO weekday: 1 = Monday ... 7 = Sunday.
  int get isoDay => day == 0 ? 7 : day;

  static const _dayNames = <int, String>{
    1: 'Monday',
    2: 'Tuesday',
    3: 'Wednesday',
    4: 'Thursday',
    5: 'Friday',
    6: 'Saturday',
    7: 'Sunday',
  };

  String get dayName => _dayNames[isoDay] ?? 'Day $day';

  factory KitchenSchedule.fromJson(Map<String, dynamic> json) {
    return KitchenSchedule(
      id: _asInt(json['id']),
      day: _asInt(json['day']) ?? 1,
      openingTime: _parseTimeOfDay((json['opening_time'] ?? '09:00').toString()),
      closingTime: _parseTimeOfDay((json['closing_time'] ?? '21:00').toString()),
    );
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static TimeOfDay _parseTimeOfDay(String raw) {
    final parts = raw.split(':');
    final h = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 9 : 9;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }
}
