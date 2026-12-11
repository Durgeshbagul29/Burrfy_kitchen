import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static String dateTime(DateTime d) => DateFormat('dd MMM, hh:mm a').format(d);
  static String date(DateTime d) => DateFormat('dd MMM yyyy').format(d);
  static String shortDate(DateTime d) => DateFormat('dd MMM').format(d);
  static String time(DateTime d) => DateFormat('hh:mm a').format(d);
  static String weekdayDate(DateTime d) =>
      DateFormat('EEEE, dd MMM yyyy').format(d);

  static String timeOfDay(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.period == DayPeriod.am ? 'AM' : 'PM'}';
  }

  static String relative(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    if (diff.inDays < 7) return '${diff.inDays} d ago';
    return shortDate(d);
  }
}
