import 'dashboard_json_utils.dart';
import 'period_summary_model.dart';

class DashboardEarningsModel {
  const DashboardEarningsModel({
    required this.year,
    this.monthlyEarnings = const <double>[],
    this.monthlyCommissions = const <double>[],
    this.totalEarning = 0,
    this.totalCommission = 0,
    this.periodSummary = const PeriodSummaryModel(),
    this.raw = const <String, dynamic>{},
  });

  final int year;
  final List<double> monthlyEarnings;
  final List<double> monthlyCommissions;
  final double totalEarning;
  final double totalCommission;
  final PeriodSummaryModel periodSummary;
  final Map<String, dynamic> raw;

  static List<double> _parseMonthlySeries(dynamic source) {
    if (source is List) {
      final list = source.map((e) => dashboardAsDouble(e) ?? 0).toList();
      if (list.length >= 12) return list.take(12).toList();
      return [...list, ...List<double>.filled(12 - list.length, 0)];
    }
    if (source is Map) {
      return List<double>.generate(12, (index) {
        final key = '${index + 1}';
        return dashboardAsDouble(source[key] ?? source[index + 1]) ?? 0;
      });
    }
    return List<double>.filled(12, 0);
  }

  factory DashboardEarningsModel.fromJson(dynamic json, {int year = 2026}) {
    final map = unwrapDashboardMap(json);
    final rawEarning = map['earning'] ??
        map['monthly_earnings'] ??
        map['earnings'] ??
        map['months'];
    final rawCommission = map['commission'] ?? map['monthly_commissions'];

    return DashboardEarningsModel(
      year: dashboardAsInt(map['year']) ?? year,
      monthlyEarnings: _parseMonthlySeries(rawEarning),
      monthlyCommissions: _parseMonthlySeries(rawCommission),
      totalEarning: dashboardAsDouble(map['total_earning'] ?? map['total']) ?? 0,
      totalCommission: dashboardAsDouble(map['total_commission']) ?? 0,
      periodSummary: PeriodSummaryModel.fromJson(map['period_summary']),
      raw: map,
    );
  }
}
