import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppFormatter {
  AppFormatter._();

  static final NumberFormat _wholeCurrency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _decimalCurrency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  /// Formats a [DateTime] into a readable date string (e.g., 11 Dec 2026).
  static String formatDate(DateTime? date, {String pattern = 'dd MMM yyyy'}) {
    date ??= DateTime.now();
    return DateFormat(pattern).format(date);
  }

  /// Formats a [DateTime] with date and time (e.g., 11 Dec, 11:16 AM).
  static String formatDateTime(DateTime date) =>
      DateFormat('dd MMM, hh:mm a').format(date);

  /// Formats a [DateTime] into a time string (e.g., 11:16 AM).
  static String formatTime(DateTime date) =>
      DateFormat('hh:mm a').format(date);

  /// Formats a [TimeOfDay] into 12-hour format (e.g., 11:16 AM).
  static String formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${time.period == DayPeriod.am ? 'AM' : 'PM'}';
  }

  /// Formats a price in Indian Rupees (₹).
  static String formatCurrency(num value) {
    return value == value.roundToDouble()
        ? _wholeCurrency.format(value)
        : _decimalCurrency.format(value);
  }

  /// Formats a numeric value using Indian locale grouping.
  static String formatNumber(num value) {
    return NumberFormat.decimalPattern('en_IN').format(value);
  }

  /// Formats a 10-digit Indian mobile number cleanly.
  static String formatPhoneNumber(String phoneNumber) {
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return '${digits.substring(0, 5)} ${digits.substring(5)}';
    }
    if (digits.length == 12 && digits.startsWith('91')) {
      return '+91 ${digits.substring(2, 7)} ${digits.substring(7)}';
    }
    return phoneNumber;
  }

  /// Formats a relative time difference (e.g., "5 min ago").
  static String formatRelativeTime(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    if (diff.inDays < 7) return '${diff.inDays} d ago';
    return formatDate(date, pattern: 'dd MMM');
  }
}
