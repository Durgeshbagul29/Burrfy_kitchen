import '../../../core/network/api_response.dart';
import '../models/dashboard_models.dart';
import '../../../core/services/dashboard_service.dart';

abstract class DashboardRepository {
  Future<OrderStatsModel> fetchOrderStats({String statisticsType = 'overall'});
  Future<DashboardEarningsModel> fetchEarnings({required int year});
  Future<List<TopFoodModel>> fetchTopFoods();
  Future<WalletSummaryModel> fetchWalletSummary();
  Future<EarningInfoModel> fetchEarningInfo();
  Future<void> updateBankInfo(BankInfoRequest request);
  Future<PaginatedResponse<WithdrawItemModel>> fetchWithdrawals({
    int limit = 25,
    int offset = 1,
  });
  Future<void> requestWithdraw(double amount);
  Future<void> cancelWithdraw(int withdrawId);
}

class ApiDashboardRepository implements DashboardRepository {
  ApiDashboardRepository(this._service);

  final DashboardService _service;

  @override
  Future<OrderStatsModel> fetchOrderStats({
    String statisticsType = 'overall',
  }) async {
    final res = await _service.getOrderStats(statisticsType: statisticsType);
    return res.data ?? const OrderStatsModel();
  }

  @override
  Future<DashboardEarningsModel> fetchEarnings({required int year}) async {
    final res = await _service.getEarnings(year: year);
    return res.data ?? DashboardEarningsModel(year: year);
  }

  @override
  Future<List<TopFoodModel>> fetchTopFoods() async {
    final res = await _service.getTopFoods();
    return res.data ?? const <TopFoodModel>[];
  }

  @override
  Future<WalletSummaryModel> fetchWalletSummary() async {
    final res = await _service.getWalletSummary();
    return res.data ?? const WalletSummaryModel();
  }

  @override
  Future<EarningInfoModel> fetchEarningInfo() async {
    final res = await _service.getEarningInfo();
    return res.data ?? const EarningInfoModel();
  }

  @override
  Future<void> updateBankInfo(BankInfoRequest request) async {
    await _service.updateBankInfo(request);
  }

  @override
  Future<PaginatedResponse<WithdrawItemModel>> fetchWithdrawals({
    int limit = 25,
    int offset = 1,
  }) async {
    final res = await _service.getWithdrawList(limit: limit, offset: offset);
    return res.data ?? const PaginatedResponse<WithdrawItemModel>(items: []);
  }

  @override
  Future<void> requestWithdraw(double amount) async {
    await _service.requestWithdraw(amount);
  }

  @override
  Future<void> cancelWithdraw(int withdrawId) async {
    await _service.cancelWithdraw(withdrawId);
  }
}
