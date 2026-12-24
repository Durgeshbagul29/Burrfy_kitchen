import 'dashboard_json_utils.dart';

class OrderStatsModel {
  const OrderStatsModel({
    this.pending = 0,
    this.confirmed = 0,
    this.cooking = 0,
    this.readyForDelivery = 0,
    this.foodOnTheWay = 0,
    this.delivered = 0,
    this.refunded = 0,
    this.scheduled = 0,
    this.all = 0,
  });

  final int pending;
  final int confirmed;
  final int cooking;
  final int readyForDelivery;
  final int foodOnTheWay;
  final int delivered;
  final int refunded;
  final int scheduled;
  final int all;

  factory OrderStatsModel.fromJson(dynamic json) {
    final map = unwrapDashboardMap(json);
    return OrderStatsModel(
      pending: dashboardAsInt(map['pending']) ?? 0,
      confirmed: dashboardAsInt(map['confirmed']) ?? 0,
      cooking: dashboardAsInt(map['cooking'] ?? map['processing']) ?? 0,
      readyForDelivery:
          dashboardAsInt(map['ready_for_delivery'] ?? map['handover']) ?? 0,
      foodOnTheWay: dashboardAsInt(map['food_on_the_way']) ?? 0,
      delivered: dashboardAsInt(map['delivered'] ?? map['completed']) ?? 0,
      refunded: dashboardAsInt(map['refunded']) ?? 0,
      scheduled: dashboardAsInt(map['scheduled']) ?? 0,
      all: dashboardAsInt(map['all'] ?? map['total']) ?? 0,
    );
  }
}
