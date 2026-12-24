import 'dashboard_json_utils.dart';

class EarningInfoModel {
  const EarningInfoModel({
    this.todayEarning = 0,
    this.weeklyEarning = 0,
    this.monthlyEarning = 0,
    this.totalEarning = 0,
    this.raw = const <String, dynamic>{},
  });

  final double todayEarning;
  final double weeklyEarning;
  final double monthlyEarning;
  final double totalEarning;
  final Map<String, dynamic> raw;

  factory EarningInfoModel.fromJson(dynamic json) {
    final map = unwrapDashboardMap(json);
    return EarningInfoModel(
      todayEarning: dashboardAsDouble(
            map['daily_earning'] ?? map['today_earning'] ?? map['today'],
          ) ??
          0,
      weeklyEarning: dashboardAsDouble(
            map['weekly_earning'] ?? map['this_week_earning'] ?? map['weekly'],
          ) ??
          0,
      monthlyEarning: dashboardAsDouble(
            map['monthely_earning'] ??
                map['monthly_earning'] ??
                map['this_month_earning'] ??
                map['monthly'],
          ) ??
          0,
      totalEarning: dashboardAsDouble(map['total_earning'] ?? map['total']) ?? 0,
      raw: map,
    );
  }
}
