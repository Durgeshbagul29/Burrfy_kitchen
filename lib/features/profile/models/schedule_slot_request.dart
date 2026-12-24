class ScheduleSlotRequest {
  const ScheduleSlotRequest({
    required this.day,
    required this.openingTime,
    required this.closingTime,
  });

  final int day;
  final String openingTime;
  final String closingTime;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'day': day,
        'opening_time': openingTime,
        'closing_time': closingTime,
      };
}
