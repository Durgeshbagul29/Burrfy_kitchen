import 'package:flutter/material.dart';

String? resolveProfileUrl(String? raw, String? base) {
  final file = nonEmptyString(raw);
  if (file == null) return null;
  if (file.startsWith('http://') || file.startsWith('https://')) {
    return file;
  }
  final normalizedBase = nonEmptyString(base)?.replaceAll(RegExp(r'/+$'), '');
  if (normalizedBase == null) return null;
  final cleanFile = file.replaceAll(RegExp(r'^/+'), '');
  return '$normalizedBase/$cleanFile';
}

String? nonEmptyString(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  if (s.isEmpty || s == 'null') return null;
  return s;
}

bool parseBool(dynamic v) => v == true || v == 1 || v == '1';

int? parseInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

double parseDouble(dynamic v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0;
  return 0;
}

DateTime? parseDateTime(dynamic v) {
  final s = nonEmptyString(v);
  if (s == null) return null;
  return DateTime.tryParse(s);
}

TimeOfDay? parseTimeOfDayOrNull(dynamic v) {
  final s = nonEmptyString(v);
  if (s == null) return null;
  final parts = s.split(':');
  if (parts.isEmpty) return null;
  final h = int.tryParse(parts[0]);
  final m = parts.length > 1 ? int.tryParse(parts[1]) : 0;
  if (h == null) return null;
  return TimeOfDay(
    hour: h.clamp(0, 23),
    minute: (m ?? 0).clamp(0, 59),
  );
}
