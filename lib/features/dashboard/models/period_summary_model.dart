import 'dashboard_json_utils.dart';

class PeriodSummaryModel {
  const PeriodSummaryModel({
    this.monthlyEarning = 0,
    this.weeklyEarning = 0,
    this.dailyEarning = 0,
  });

  final double monthlyEarning;
  final double weeklyEarning;
  final double dailyEarning;

  factory PeriodSummaryModel.fromJson(dynamic json) {
    final map = unwrapDashboardMap(json);
    return PeriodSummaryModel(
      monthlyEarning: dashboardAsDouble(
            map['monthely_earning'] ??
                map['monthly_earning'] ??
                map['monthly'],
          ) ??
          0,
      weeklyEarning:
          dashboardAsDouble(map['weekly_earning'] ?? map['weekly']) ?? 0,
      dailyEarning:
          dashboardAsDouble(map['daily_earning'] ?? map['daily']) ?? 0,
    );
  }
}
