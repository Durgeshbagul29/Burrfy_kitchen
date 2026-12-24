import 'package:burrfy_kitchen/features/dashboard/models/bank_info_request.dart';
import 'package:burrfy_kitchen/features/dashboard/models/dashboard_earnings_model.dart';
import 'package:burrfy_kitchen/features/dashboard/models/earning_info_model.dart';
import 'package:burrfy_kitchen/features/dashboard/models/order_stats_model.dart';
import 'package:burrfy_kitchen/features/dashboard/models/top_food_model.dart';
import 'package:burrfy_kitchen/features/dashboard/models/wallet_summary_model.dart';
import 'package:burrfy_kitchen/features/dashboard/models/withdraw_item_model.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';
import '../network/api_response.dart';

/// Handles Phase 5 Dashboard, Earnings & Wallet API endpoints via [ApiClient].
class DashboardService {
  const DashboardService(this._client);

  final ApiClient _client;

  Future<ApiResponse<OrderStatsModel>> getOrderStats({
    String statisticsType = 'overall',
  }) {
    return _client.get<OrderStatsModel>(
      ApiEndpoints.dashboardOrderStats,
      queryParameters: <String, dynamic>{'statistics_type': statisticsType},
      parser: OrderStatsModel.fromJson,
    );
  }

  Future<ApiResponse<DashboardEarningsModel>> getEarnings({required int year}) {
    return _client.get<DashboardEarningsModel>(
      ApiEndpoints.dashboardEarnings,
      queryParameters: <String, dynamic>{'year': year},
      parser: (raw) => DashboardEarningsModel.fromJson(raw, year: year),
    );
  }

  Future<ApiResponse<List<TopFoodModel>>> getTopFoods() {
    return _client.get<List<TopFoodModel>>(
      ApiEndpoints.dashboardTopFoods,
      parser: (raw) => PaginatedResponse<TopFoodModel>.fromJson(
        raw,
        itemParser: TopFoodModel.fromJson,
        listKeys: const ['top_selling', 'top_foods', 'foods', 'data', 'items'],
      ).items,
    );
  }

  Future<ApiResponse<WalletSummaryModel>> getWalletSummary() {
    return _client.get<WalletSummaryModel>(
      ApiEndpoints.wallet,
      parser: WalletSummaryModel.fromJson,
    );
  }

  Future<ApiResponse<EarningInfoModel>> getEarningInfo() {
    return _client.get<EarningInfoModel>(
      ApiEndpoints.earningInfo,
      parser: EarningInfoModel.fromJson,
    );
  }

  Future<ApiResponse<void>> updateBankInfo(BankInfoRequest request) {
    return _client.post<void>(
      ApiEndpoints.updateBankInfo,
      data: <String, dynamic>{
        ...request.toJson(),
        '_method': 'PUT',
      },
    );
  }

  Future<ApiResponse<PaginatedResponse<WithdrawItemModel>>> getWithdrawList({
    int limit = 25,
    int offset = 1,
  }) {
    return _client.get<PaginatedResponse<WithdrawItemModel>>(
      ApiEndpoints.withdrawList,
      queryParameters: <String, dynamic>{'limit': limit, 'offset': offset},
      parser: (raw) => PaginatedResponse<WithdrawItemModel>.fromJson(
        raw,
        itemParser: WithdrawItemModel.fromJson,
        listKeys: const ['withdraw_requests', 'withdraws', 'data', 'items'],
      ),
    );
  }

  Future<ApiResponse<void>> requestWithdraw(double amount) {
    return _client.post<void>(
      ApiEndpoints.requestWithdraw,
      data: <String, dynamic>{'amount': amount},
    );
  }

  Future<ApiResponse<void>> cancelWithdraw(dynamic withdrawId) {
    return _client.post<void>(
      ApiEndpoints.cancelWithdraw(withdrawId),
      data: const <String, dynamic>{'_method': 'DELETE'},
    );
  }
}
