import 'package:burrfy_kitchen/features/profile/models/kitchen_schedule.dart';

/// Response model for `POST /api/v1/kitchen/update-active-status`.
class ActiveStatusResponse {
  const ActiveStatusResponse({
    this.active,
    this.message,
  });

  final bool? active;
  final String? message;

  factory ActiveStatusResponse.fromJson(dynamic raw) {
    final map = raw is Map
        ? Map<String, dynamic>.from(raw)
        : const <String, dynamic>{};
    final restaurantRaw = map['restaurant'] is Map
        ? Map<String, dynamic>.from(map['restaurant'] as Map)
        : null;
    final dataRaw = map['data'] is Map
        ? Map<String, dynamic>.from(map['data'] as Map)
        : null;
    final activeRaw = map['active'] ??
        restaurantRaw?['active'] ??
        dataRaw?['active'];
    bool? active;
    if (activeRaw != null) {
      active = activeRaw == true ||
          activeRaw == 1 ||
          activeRaw == '1' ||
          activeRaw.toString().toLowerCase() == 'true';
    }
    final msg = map['message']?.toString().trim();
    return ActiveStatusResponse(
      active: active,
      message: (msg != null && msg.isNotEmpty) ? msg : null,
    );
  }
}

/// Response model for `PUT /api/v1/kitchen/update-business-setup`.
class BusinessSetupResponse {
  const BusinessSetupResponse({
    this.message,
    this.restaurant = const <String, dynamic>{},
  });

  final String? message;
  final Map<String, dynamic> restaurant;

  factory BusinessSetupResponse.fromJson(dynamic raw) {
    final map = raw is Map
        ? Map<String, dynamic>.from(raw)
        : const <String, dynamic>{};
    final restaurantRaw = map['restaurant'];
    final msg = map['message']?.toString().trim();
    return BusinessSetupResponse(
      message: (msg != null && msg.isNotEmpty) ? msg : null,
      restaurant: restaurantRaw is Map
          ? Map<String, dynamic>.from(restaurantRaw)
          : const <String, dynamic>{},
    );
  }
}

/// Response model for `POST /api/v1/kitchen/schedule/store`.
class StoreScheduleResponse {
  const StoreScheduleResponse({
    this.message,
    this.schedule,
  });

  final String? message;
  final KitchenSchedule? schedule;

  factory StoreScheduleResponse.fromJson(dynamic raw) {
    final map = raw is Map
        ? Map<String, dynamic>.from(raw)
        : const <String, dynamic>{};
    final scheduleRaw = map['schedule'];
    final msg = map['message']?.toString().trim();
    return StoreScheduleResponse(
      message: (msg != null && msg.isNotEmpty) ? msg : null,
      schedule: scheduleRaw is Map
          ? KitchenSchedule.fromJson(Map<String, dynamic>.from(scheduleRaw))
          : null,
    );
  }
}
