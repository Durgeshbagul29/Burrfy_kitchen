class PauseHistoryEntry {
  const PauseHistoryEntry({
    required this.startDate,
    this.endDate,
    this.reason,
    this.days,
    this.status,
  });

  final DateTime? startDate;
  final DateTime? endDate;
  final String? reason;
  final int? days;
  final String? status;

  factory PauseHistoryEntry.fromJson(Map<String, dynamic> json) {
    final start = DateTime.tryParse(
      (json['start_date'] ?? json['pause_start'] ?? json['from_date'] ?? '')
          .toString(),
    );
    final end = DateTime.tryParse(
      (json['end_date'] ?? json['pause_end'] ?? json['to_date'] ?? '')
          .toString(),
    );
    final rawDays = json['days'] ?? json['pause_days'] ?? json['total_days'];
    final days = rawDays is int
        ? rawDays
        : rawDays is num
            ? rawDays.toInt()
            : int.tryParse(rawDays?.toString() ?? '');
    return PauseHistoryEntry(
      startDate: start,
      endDate: end,
      reason: json['reason']?.toString(),
      days: days,
      status: json['status']?.toString(),
    );
  }
}
