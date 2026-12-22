import 'tiffin_delivery_model.dart';

class DailyTiffinDeliveriesModel {
  const DailyTiffinDeliveriesModel({
    required this.date,
    this.lunch = const <TiffinDeliveryModel>[],
    this.dinner = const <TiffinDeliveryModel>[],
  });

  final String date;
  final List<TiffinDeliveryModel> lunch;
  final List<TiffinDeliveryModel> dinner;

  bool get isEmpty => lunch.isEmpty && dinner.isEmpty;
  int get totalCount => lunch.length + dinner.length;

  factory DailyTiffinDeliveriesModel.fromJson(dynamic raw, String fallbackDate) {
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      final date = (map['date'] ?? fallbackDate).toString();
      if (map.containsKey('lunch') || map.containsKey('dinner')) {
        final rawLunch = map['lunch'];
        final rawDinner = map['dinner'];
        return DailyTiffinDeliveriesModel(
          date: date,
          lunch: rawLunch is List
              ? rawLunch
                  .whereType<Map>()
                  .map(
                    (e) => TiffinDeliveryModel.fromJson(
                      Map<String, dynamic>.from(e),
                      defaultMealType: 'lunch',
                    ),
                  )
                  .toList()
              : const <TiffinDeliveryModel>[],
          dinner: rawDinner is List
              ? rawDinner
                  .whereType<Map>()
                  .map(
                    (e) => TiffinDeliveryModel.fromJson(
                      Map<String, dynamic>.from(e),
                      defaultMealType: 'dinner',
                    ),
                  )
                  .toList()
              : const <TiffinDeliveryModel>[],
        );
      }
      final flat = map['deliveries'] ?? map['data'] ?? map['items'];
      if (flat is List) {
        final items = flat
            .whereType<Map>()
            .map((e) => TiffinDeliveryModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        return DailyTiffinDeliveriesModel(
          date: date,
          lunch: items
              .where((d) => !d.mealType.toLowerCase().contains('dinner'))
              .toList(),
          dinner: items
              .where((d) => d.mealType.toLowerCase().contains('dinner'))
              .toList(),
        );
      }
    }
    if (raw is List) {
      final items = raw
          .whereType<Map>()
          .map((e) => TiffinDeliveryModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return DailyTiffinDeliveriesModel(
        date: fallbackDate,
        lunch: items
            .where((d) => !d.mealType.toLowerCase().contains('dinner'))
            .toList(),
        dinner: items
            .where((d) => d.mealType.toLowerCase().contains('dinner'))
            .toList(),
      );
    }
    return DailyTiffinDeliveriesModel(date: fallbackDate);
  }
}
