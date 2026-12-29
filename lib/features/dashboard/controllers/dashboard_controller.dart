import 'package:get/get.dart';

import '../../../core/network/api_exceptions.dart';
import '../../../core/widgets/app_snackbar.dart';
import 'package:burrfy_kitchen/features/dashboard/models/bank_info_request.dart';
import 'package:burrfy_kitchen/features/dashboard/models/dashboard_earnings_model.dart';
import 'package:burrfy_kitchen/features/dashboard/models/earning_info_model.dart';
import 'package:burrfy_kitchen/features/dashboard/models/order_stats_model.dart';
import 'package:burrfy_kitchen/features/dashboard/models/top_food_model.dart';
import 'package:burrfy_kitchen/features/dashboard/models/wallet_summary_model.dart';
import 'package:burrfy_kitchen/features/dashboard/models/withdraw_item_model.dart';
import '../../../core/repositories/dashboard_repository.dart';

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
  final isWithdrawalsLoading = false.obs;
  final isWithdrawalsLoadingMore = false.obs;
  final hasMoreWithdrawals = false.obs;
  final totalWithdrawals = 0.obs;
  final isSubmitting = false.obs;
  final isAmountVisible = false.obs;
  final lastUpdatedAt = DateTime.now().obs;
  final errorMessage = RxnString();

  static const int withdrawalsPageSize = 25;
  int _withdrawalsOffset = 1;

  final orderStatsError = RxnString();
  final earningsError = RxnString();
  final topFoodsError = RxnString();
  final walletError = RxnString();
  final earningInfoError = RxnString();
  final withdrawalsError = RxnString();

  final hasOrderStatsLoaded = false.obs;
  final hasEarningsLoaded = false.obs;
  final hasTopFoodsLoaded = false.obs;
  final hasWalletLoaded = false.obs;
  final hasEarningInfoLoaded = false.obs;
  final hasWithdrawalsLoaded = false.obs;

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

    final errors = <String>[];

    Future<void> loadOne(
      Future<void> Function() task,
      RxnString targetError,
      String fallbackMessage,
    ) async {
      targetError.value = null;
      try {
        await task();
      } on ApiException catch (e) {
        targetError.value = e.message;
        errors.add(e.message);
      } catch (_) {
        targetError.value = fallbackMessage;
        errors.add(fallbackMessage);
      }
    }

    try {
      await Future.wait<void>([
        loadOne(
          () async {
            orderStats.value = await _repo.fetchOrderStats(
              statisticsType: selectedStatsType.value,
            );
            hasOrderStatsLoaded.value = true;
          },
          orderStatsError,
          'Could not load order stats.',
        ),
        loadOne(
          () async {
            earnings.value = await _repo.fetchEarnings(year: targetYear);
            hasEarningsLoaded.value = true;
          },
          earningsError,
          'Could not load earnings.',
        ),
        loadOne(
          () async {
            topFoods.assignAll(await _repo.fetchTopFoods());
            hasTopFoodsLoaded.value = true;
          },
          topFoodsError,
          'Could not load top foods.',
        ),
        loadOne(
          () async {
            wallet.value = await _repo.fetchWalletSummary();
            hasWalletLoaded.value = true;
          },
          walletError,
          'Could not load wallet summary.',
        ),
        loadOne(
          () async {
            earningInfo.value = await _repo.fetchEarningInfo();
            hasEarningInfoLoaded.value = true;
          },
          earningInfoError,
          'Could not load earning info.',
        ),
        loadOne(
          () async {
            _withdrawalsOffset = 1;
            final res = await _repo.fetchWithdrawals(
              limit: withdrawalsPageSize,
              offset: _withdrawalsOffset,
            );
            withdrawals.assignAll(res.items);
            totalWithdrawals.value =
                res.totalSize > 0 ? res.totalSize : res.items.length;
            hasMoreWithdrawals.value = res.items.length >= withdrawalsPageSize &&
                (res.totalSize <= 0 || withdrawals.length < res.totalSize);
            hasWithdrawalsLoaded.value = true;
          },
          withdrawalsError,
          'Could not load withdrawals.',
        ),
      ]);

      if (errors.isNotEmpty) {
        errorMessage.value = errors.first;
        if (errors.length == 6) {
          AppSnackbar.error('Could not load dashboard', errors.first);
        }
      } else {
        lastUpdatedAt.value = DateTime.now();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> changeYear(int year) async {
    if (selectedYear.value == year && !isEarningsLoading.value) return;
    selectedYear.value = year;
    isEarningsLoading.value = true;
    earningsError.value = null;
    try {
      earnings.value = await _repo.fetchEarnings(year: year);
      hasEarningsLoaded.value = true;
    } on ApiException catch (e) {
      earningsError.value = e.message;
      AppSnackbar.error('Could not load earnings', e.message);
    } catch (_) {
      earningsError.value = 'Could not load earnings.';
      AppSnackbar.error('Could not load earnings', 'Please try again.');
    } finally {
      isEarningsLoading.value = false;
    }
  }

  Future<void> changeStatisticsType(String type) async {
    if (selectedStatsType.value == type && !isStatsLoading.value) return;
    selectedStatsType.value = type;
    isStatsLoading.value = true;
    orderStatsError.value = null;
    try {
      orderStats.value = await _repo.fetchOrderStats(statisticsType: type);
      hasOrderStatsLoaded.value = true;
    } on ApiException catch (e) {
      orderStatsError.value = e.message;
      AppSnackbar.error('Could not load order stats', e.message);
    } catch (_) {
      orderStatsError.value = 'Could not load order stats.';
      AppSnackbar.error('Could not load order stats', 'Please try again.');
    } finally {
      isStatsLoading.value = false;
    }
  }

  Future<void> refreshWalletAndWithdrawals({bool silent = false}) async {
    if (!silent) {
      isWithdrawalsLoading.value = true;
      walletError.value = null;
      withdrawalsError.value = null;
      _withdrawalsOffset = 1;
    }
    try {
      await Future.wait<void>([
        () async {
          try {
            wallet.value = await _repo.fetchWalletSummary();
            hasWalletLoaded.value = true;
          } on ApiException catch (e) {
            if (!silent) walletError.value = e.message;
          } catch (_) {
            if (!silent) walletError.value = 'Could not load wallet summary.';
          }
        }(),
        () async {
          try {
            final res = await _repo.fetchWithdrawals(
              limit: withdrawalsPageSize,
              offset: 1,
            );
            if (silent && _withdrawalsOffset > 1) {
              final incomingIds = res.items.map((w) => w.id).toSet();
              final remaining = withdrawals
                  .where((w) => !incomingIds.contains(w.id))
                  .toList();
              withdrawals.assignAll([...res.items, ...remaining]);
            } else {
              withdrawals.assignAll(res.items);
            }
            totalWithdrawals.value =
                res.totalSize > 0 ? res.totalSize : res.items.length;
            hasMoreWithdrawals.value = res.items.length >= withdrawalsPageSize &&
                (res.totalSize <= 0 || withdrawals.length < res.totalSize);
            hasWithdrawalsLoaded.value = true;
          } on ApiException catch (e) {
            if (!silent) withdrawalsError.value = e.message;
          } catch (_) {
            if (!silent) {
              withdrawalsError.value = 'Could not load withdrawals.';
            }
          }
        }(),
      ]);
    } finally {
      if (!silent) {
        isWithdrawalsLoading.value = false;
      }
    }
  }

  Future<void> loadMoreWithdrawals() async {
    if (isWithdrawalsLoading.value ||
        isWithdrawalsLoadingMore.value ||
        !hasMoreWithdrawals.value) {
      return;
    }
    isWithdrawalsLoadingMore.value = true;
    final nextOffset = _withdrawalsOffset + 1;
    try {
      final res = await _repo.fetchWithdrawals(
        limit: withdrawalsPageSize,
        offset: nextOffset,
      );
      _withdrawalsOffset = nextOffset;
      final existingIds = withdrawals.map((w) => w.id).toSet();
      final newItems =
          res.items.where((w) => !existingIds.contains(w.id)).toList();
      withdrawals.addAll(newItems);
      totalWithdrawals.value =
          res.totalSize > 0 ? res.totalSize : withdrawals.length;
      hasMoreWithdrawals.value = newItems.isNotEmpty &&
          res.items.length >= withdrawalsPageSize &&
          (res.totalSize <= 0 || withdrawals.length < res.totalSize);
    } on ApiException catch (e) {
      AppSnackbar.error('Could not load more withdrawals', e.message);
    } catch (_) {
      AppSnackbar.error('Could not load more withdrawals', 'Please try again.');
    } finally {
      isWithdrawalsLoadingMore.value = false;
    }
  }

  Future<bool> updateBankInfo(BankInfoRequest request) async {
    isSubmitting.value = true;
    try {
      await _repo.updateBankInfo(request);
      await refreshWalletAndWithdrawals();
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
      await refreshWalletAndWithdrawals();
      AppSnackbar.success('Withdrawal requested', 'Request submitted.');
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Withdrawal failed', e.message);
      return false;
    } catch (_) {
      AppSnackbar.error('Withdrawal failed', 'Could not submit withdrawal.');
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
      await refreshWalletAndWithdrawals();
      AppSnackbar.success('Cancelled', 'Withdrawal request cancelled.');
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Cancel failed', e.message);
      return false;
    } catch (_) {
      AppSnackbar.error('Cancel failed', 'Could not cancel withdrawal.');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
