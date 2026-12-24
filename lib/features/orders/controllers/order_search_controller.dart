import 'dart:async';

import 'package:get/get.dart';

import '../../../core/network/api_exceptions.dart';
import '../../../core/widgets/app_snackbar.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';
import '../../../core/repositories/order_repository.dart';

/// Manages remote order search against `GET /api/v1/kitchen/orders/search`.
class OrderSearchController extends GetxController {
  OrderSearchController(this._repo);

  final OrderRepository _repo;

  static const int pageSize = 10;
  static const Duration _debounceDuration = Duration(milliseconds: 400);

  final query = ''.obs;
  final results = <OrderModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasSearched = false.obs;
  final hasMore = false.obs;
  final totalSize = 0.obs;
  final errorMessage = RxnString();

  int _currentOffset = 1;
  int _requestSeq = 0;
  Timer? _debounce;

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  void onQueryChanged(String value) {
    query.value = value;
    _debounce?.cancel();

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _resetState();
      return;
    }

    _debounce = Timer(_debounceDuration, () {
      search(trimmed);
    });
  }

  Future<void> search([String? rawQuery]) async {
    _debounce?.cancel();
    final trimmed = (rawQuery ?? query.value).trim();
    query.value = trimmed;

    if (trimmed.isEmpty) {
      _resetState();
      return;
    }

    final seq = ++_requestSeq;
    _currentOffset = 1;
    isLoading.value = true;
    isLoadingMore.value = false;
    errorMessage.value = null;
    hasSearched.value = true;

    try {
      final page = await _repo.searchOrdersPage(
        trimmed,
        limit: pageSize,
        offset: _currentOffset,
      );
      if (seq != _requestSeq) return;

      results.assignAll(page.items);
      totalSize.value =
          page.totalSize > 0 ? page.totalSize : page.items.length;
      hasMore.value = _computeHasMore(
        fetchedCount: page.items.length,
        totalSize: page.totalSize,
      );
    } on ApiException catch (e) {
      if (seq != _requestSeq) return;
      results.clear();
      totalSize.value = 0;
      hasMore.value = false;
      errorMessage.value = e.message;
    } catch (_) {
      if (seq != _requestSeq) return;
      results.clear();
      totalSize.value = 0;
      hasMore.value = false;
      errorMessage.value = 'Could not search orders. Please try again.';
    } finally {
      if (seq == _requestSeq) {
        isLoading.value = false;
      }
    }
  }

  Future<void> loadMore() async {
    final trimmed = query.value.trim();
    if (trimmed.isEmpty ||
        isLoading.value ||
        isLoadingMore.value ||
        !hasMore.value) {
      return;
    }

    final seq = _requestSeq;
    final nextOffset = _currentOffset + 1;
    isLoadingMore.value = true;

    try {
      final page = await _repo.searchOrdersPage(
        trimmed,
        limit: pageSize,
        offset: nextOffset,
      );
      if (seq != _requestSeq) return;

      _currentOffset = nextOffset;
      final existingIds = results.map((o) => o.id).toSet();
      final newItems =
          page.items.where((o) => !existingIds.contains(o.id)).toList();
      results.addAll(newItems);
      totalSize.value = page.totalSize > 0 ? page.totalSize : results.length;
      hasMore.value = newItems.isNotEmpty &&
          _computeHasMore(
            fetchedCount: page.items.length,
            totalSize: page.totalSize,
          );
    } on ApiException catch (e) {
      if (seq != _requestSeq) return;
      AppSnackbar.error('Could not load more orders', e.message);
    } catch (_) {
      if (seq != _requestSeq) return;
      AppSnackbar.error('Could not load more orders', 'Please try again.');
    } finally {
      if (seq == _requestSeq) {
        isLoadingMore.value = false;
      }
    }
  }

  void clear() {
    _debounce?.cancel();
    query.value = '';
    _resetState();
  }

  void _resetState() {
    _requestSeq++;
    _currentOffset = 1;
    results.clear();
    totalSize.value = 0;
    hasMore.value = false;
    hasSearched.value = false;
    isLoading.value = false;
    isLoadingMore.value = false;
    errorMessage.value = null;
  }

  bool _computeHasMore({
    required int fetchedCount,
    required int totalSize,
  }) {
    if (fetchedCount < pageSize) return false;
    if (totalSize > 0) return results.length < totalSize;
    return true;
  }
}
