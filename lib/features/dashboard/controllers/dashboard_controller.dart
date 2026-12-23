import 'package:get/get.dart';

import '../../../core/network/api_exceptions.dart';
import '../../../core/network/api_response.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../models/dashboard_models.dart';
import '../repositories/dashboard_repository.dart';

class DashboardController extends GetxController {
  DashboardController(this._repo);

  final DashboardRepository _repo;

  final orderStats = const OrderStatsModel().obs;
  final selectedStatsType = 'overall'.obs;
  final selectedYear = DateTime.now().year.obs;
  final earnings = DashboardEarningsModel(year: DateTime.now().year).obs;
  final topFoods = <TopFoodModel>[].obs;
  final wallet = const WalletSummaryModel().obs;
  final earningInfo = const EarningInfoModel().obs;
  final withdrawals = <WithdrawItemModel>[].obs;

  final isLoading = false.obs;
  final isStatsLoading = false.obs;
  final isEarningsLoading = false.obs;
  final isSubmitting = false.obs;
  final isAmountVisible = true.obs;
  final lastUpdatedAt = DateTime.now().obs;
  final errorMessage = RxnString();

  void toggleAmountVisibility() {
    isAmountVisible.value = !isAmountVisible.value;
  }

  List<int> get availableYears {
    final current = DateTime.now().year;
    return [current, current - 1, current - 2, current - 3];
  }

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  Future<void> loadDashboard({int? year}) async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;
    final targetYear = year ?? selectedYear.value;
    selectedYear.value = targetYear;
    try {
      final results = await Future.wait<dynamic>([
        _repo.fetchOrderStats(statisticsType: selectedStatsType.value),
        _repo.fetchEarnings(year: targetYear),
        _repo.fetchTopFoods(),
        _repo.fetchWalletSummary(),
        _repo.fetchEarningInfo(),
        _repo.fetchWithdrawals(),
      ]);
      orderStats.value = results[0] as OrderStatsModel;
      earnings.value = results[1] as DashboardEarningsModel;
      topFoods.assignAll(results[2] as List<TopFoodModel>);
      wallet.value = results[3] as WalletSummaryModel;
      earningInfo.value = results[4] as EarningInfoModel;
      withdrawals.assignAll(
        (results[5] as PaginatedResponse<WithdrawItemModel>).items,
      );
      lastUpdatedAt.value = DateTime.now();
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      AppSnackbar.error('Could not load dashboard', e.message);
    } catch (_) {
      errorMessage.value = 'Could not load dashboard metrics.';
      AppSnackbar.error('Could not load dashboard', 'Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> changeYear(int year) async {
    if (selectedYear.value == year && !isEarningsLoading.value) return;
    selectedYear.value = year;
    isEarningsLoading.value = true;
    try {
      earnings.value = await _repo.fetchEarnings(year: year);
    } on ApiException catch (e) {
      AppSnackbar.error('Could not load earnings', e.message);
    } catch (_) {
      AppSnackbar.error('Could not load earnings', 'Please try again.');
    } finally {
      isEarningsLoading.value = false;
    }
  }

  Future<void> changeStatisticsType(String type) async {
    if (selectedStatsType.value == type && !isStatsLoading.value) return;
    selectedStatsType.value = type;
    isStatsLoading.value = true;
    try {
      orderStats.value = await _repo.fetchOrderStats(statisticsType: type);
    } on ApiException catch (e) {
      AppSnackbar.error('Could not load order stats', e.message);
    } catch (_) {
      AppSnackbar.error('Could not load order stats', 'Please try again.');
    } finally {
      isStatsLoading.value = false;
    }
  }

  Future<bool> updateBankInfo(BankInfoRequest request) async {
    isSubmitting.value = true;
    try {
      await _repo.updateBankInfo(request);
      AppSnackbar.success('Bank Info Saved', 'Your bank details are updated.');
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Update failed', e.message);
      return false;
    } catch (_) {
      AppSnackbar.error('Update failed', 'Could not update bank info.');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> requestWithdraw(double amount) async {
    isSubmitting.value = true;
    try {
      await _repo.requestWithdraw(amount);
      await loadDashboard();
      AppSnackbar.success('Withdrawal requested', 'Request submitted.');
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Withdrawal failed', e.message);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> cancelWithdraw(int withdrawId) async {
    isSubmitting.value = true;
    try {
      await _repo.cancelWithdraw(withdrawId);
      withdrawals.removeWhere((w) => w.id == withdrawId);
      AppSnackbar.success('Cancelled', 'Withdrawal request cancelled.');
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Cancel failed', e.message);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
