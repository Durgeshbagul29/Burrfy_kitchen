class CancelledMealEntry {
  const CancelledMealEntry({
    required this.date,
    required this.mealType,
    this.reason,
  });

  final DateTime? date;
  final String mealType;
  final String? reason;

  factory CancelledMealEntry.fromJson(Map<String, dynamic> json) {
    return CancelledMealEntry(
      date: DateTime.tryParse(
        (json['date'] ?? json['cancel_date'] ?? json['delivery_date'] ?? '')
            .toString(),
      ),
      mealType: (json['meal_type'] ?? json['meal'] ?? 'meal').toString(),
      reason: json['reason']?.toString(),
    );
  }
}
