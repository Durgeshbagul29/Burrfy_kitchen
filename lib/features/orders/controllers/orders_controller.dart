import 'package:get/get.dart';

import '../../../core/network/api_exceptions.dart';
import '../../../core/widgets/app_snackbar.dart';
import 'package:burrfy_kitchen/features/orders/models/order_enums.dart';
import 'package:burrfy_kitchen/features/orders/models/order_invoice_model.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';
import 'package:burrfy_kitchen/features/orders/models/order_tab_counts.dart';
import 'package:burrfy_kitchen/features/orders/models/order_timeline_entry.dart';
import '../../../core/repositories/order_repository.dart';

class OrdersController extends GetxController {
  OrdersController(this._repo);

  final OrderRepository _repo;

  static const int pageSize = 15;

  final orders = <OrderModel>[].obs;
  final isLoading = true.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;
  final totalOrders = 0.obs;
  final errorMessage = RxnString();
  final selectedStatus = Rxn<OrderStatus>();
  final searchQuery = ''.obs;

  final selectedOrder = Rxn<OrderModel>();
  final isDetailsLoading = false.obs;
  final detailsError = RxnString();
  final tabCounts = Rxn<OrderTabCounts>();

  int _currentOffset = 1;
  bool _isSilentRefreshing = false;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load({bool silent = false}) async {
    if (silent && (isLoading.value || _isSilentRefreshing)) return;

    if (silent) {
      _isSilentRefreshing = true;
    } else {
      isLoading.value = true;
      isLoadingMore.value = false;
      errorMessage.value = null;
      _currentOffset = 1;
    }

    try {
      final result = await _repo.fetchOrdersPage(
        status: 'all',
        limit: pageSize,
        offset: 1,
      );
      final page = result.page;
      if (result.tabCounts != null) tabCounts.value = result.tabCounts;

      if (silent && _currentOffset > 1) {
        final incomingIds = page.items.map((o) => o.id).toSet();
        final remaining =
            orders.where((o) => !incomingIds.contains(o.id)).toList();
        orders.assignAll([...page.items, ...remaining]);
      } else {
        orders.assignAll(page.items);
      }

      totalOrders.value =
          page.totalSize > 0 ? page.totalSize : page.items.length;
      hasMore.value = _computeHasMore(
        fetchedCount: page.items.length,
        totalSize: page.totalSize,
      );
    } on ApiException catch (e) {
      if (!silent) {
        errorMessage.value = e.message;
        AppSnackbar.error('Could not load orders', e.message);
      }
    } catch (_) {
      if (!silent) {
        errorMessage.value = 'Could not load orders. Please try again.';
        AppSnackbar.error('Could not load orders', 'Please try again.');
      }
    } finally {
      if (silent) {
        _isSilentRefreshing = false;
      } else {
        isLoading.value = false;
      }
    }
  }

  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
    final nextOffset = _currentOffset + 1;
    try {
      final result = await _repo.fetchOrdersPage(
        status: 'all',
        limit: pageSize,
        offset: nextOffset,
      );
      final page = result.page;
      if (result.tabCounts != null) tabCounts.value = result.tabCounts;
      _currentOffset = nextOffset;
      final existingIds = orders.map((o) => o.id).toSet();
      final newItems =
          page.items.where((o) => !existingIds.contains(o.id)).toList();
      orders.addAll(newItems);
      if (page.totalSize > 0) {
        totalOrders.value = page.totalSize;
      } else {
        totalOrders.value = orders.length;
      }
      hasMore.value = newItems.isNotEmpty &&
          _computeHasMore(
            fetchedCount: page.items.length,
            totalSize: page.totalSize,
          );
    } on ApiException catch (e) {
      AppSnackbar.error('Could not load more orders', e.message);
    } catch (_) {
      AppSnackbar.error(
        'Could not load more orders',
        'Please try again.',
      );
    } finally {
      isLoadingMore.value = false;
    }
  }

  bool _computeHasMore({
    required int fetchedCount,
    required int totalSize,
  }) {
    if (fetchedCount < pageSize) return false;
    if (totalSize > 0) return orders.length < totalSize;
    return true;
  }

  OrderModel? byId(String id) => orders.firstWhereOrNull((o) => o.id == id);

  Future<void> loadOrderDetails(String id, {bool silent = false}) async {
    if (!silent) {
      isDetailsLoading.value = true;
      detailsError.value = null;
      selectedOrder.value = byId(id);
    }
    try {
      final detailed = await _repo.fetchOrderDetails(id);
      if (selectedOrder.value?.id == id || !silent) {
        selectedOrder.value = detailed;
      }
      final index = orders.indexWhere((o) => o.id == id);
      if (index != -1) orders[index] = detailed;
    } on ApiException catch (e) {
      if (!silent) {
        detailsError.value = e.message;
        if (selectedOrder.value == null) {
          AppSnackbar.error('Could not load order details', e.message);
        }
      }
    } catch (_) {
      if (!silent) {
        detailsError.value = 'Could not load order details. Please try again.';
        if (selectedOrder.value == null) {
          AppSnackbar.error('Could not load order details', 'Please try again.');
        }
      }
    } finally {
      if (!silent) {
        isDetailsLoading.value = false;
      }
    }
  }

  int countOf(OrderStatus s) {
    final tc = tabCounts.value;
    if (tc != null) {
      return switch (s) {
        OrderStatus.newOrder => tc.pending,
        OrderStatus.accepted => tc.confirmed,
        OrderStatus.preparing => tc.cooking,
        OrderStatus.ready => tc.readyForDelivery + tc.foodOnTheWay,
        OrderStatus.completed => tc.delivered,
        OrderStatus.cancelled => tc.canceled + tc.refunded,
      };
    }
    return orders.where((o) => o.status == s).length;
  }

  Future<bool> updatePaymentReference(
    String id,
    String transactionReference,
  ) async {
    try {
      await _repo.updatePaymentReference(id, transactionReference.trim());
      await loadOrderDetails(id);
      AppSnackbar.success(
        'Payment reference updated',
        'Transaction ID saved for order #$id.',
      );
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Update failed', e.message);
      return false;
    } catch (_) {
      AppSnackbar.error('Update failed', 'Could not update payment reference.');
      return false;
    }
  }

  Future<OrderInvoiceModel?> fetchInvoice(String id) async {
    try {
      return await _repo.fetchOrderInvoice(id);
    } on ApiException catch (e) {
      AppSnackbar.error('Could not load invoice', e.message);
      return null;
    } catch (_) {
      AppSnackbar.error('Could not load invoice', 'Please try again.');
      return null;
    }
  }

  List<OrderModel> get filteredOrders {
    final q = searchQuery.value.trim().toLowerCase();
    final status = selectedStatus.value;
    return orders.where((o) {
      if (status != null && o.status != status) return false;
      if (q.isEmpty) return true;
      return o.id.toLowerCase().contains(q) ||
          o.customerName.toLowerCase().contains(q) ||
          o.customerPhone.contains(q) ||
          o.items.any((i) => i.name.toLowerCase().contains(q));
    }).toList();
  }

  Future<bool> _transition(
    String id,
    OrderStatus to,
    String timelineTitle, {
    int? prep,
    String? reason,
    String? otp,
  }) async {
    final order = byId(id) ??
        (selectedOrder.value?.id == id ? selectedOrder.value : null);
    if (order == null) return false;
    if (!order.canMoveTo(to)) {
      AppSnackbar.error('Action not allowed',
          'An order that is ${order.status.label.toLowerCase()} cannot be marked ${to.label.toLowerCase()}.');
      return false;
    }
    try {
      final updated = order.copyWith(
        status: to,
        prepMinutes: prep,
        rejectionReason: reason,
        timeline: [
          ...order.timeline,
          OrderTimelineEntry(timelineTitle, DateTime.now()),
        ],
      );
      final saved = await _repo.saveOrder(updated, otp: otp);
      final i = orders.indexWhere((o) => o.id == id);
      if (i != -1) orders[i] = saved;
      if (selectedOrder.value?.id == id) selectedOrder.value = saved;
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Update failed', e.message);
      return false;
    } catch (e) {
      AppSnackbar.error('Update failed', 'Could not update order #$id.');
      return false;
    }
  }

  Future<void> acceptOrder(String id, int minutes) async {
    if (await _transition(id, OrderStatus.accepted,
        'Order accepted Â· ready in $minutes min',
        prep: minutes)) {
      AppSnackbar.success(
          'Order accepted', 'Order #$id will be ready in $minutes minutes.');
    }
  }

  Future<void> rejectOrder(String id, String reason) async {
    if (await _transition(
        id, OrderStatus.cancelled, 'Order rejected Â· $reason',
        reason: reason)) {
      AppSnackbar.info('Order rejected', 'Order #$id has been rejected.');
    }
  }

  Future<void> startPreparing(String id) async {
    if (await _transition(id, OrderStatus.preparing, 'Preparation started')) {
      AppSnackbar.success('Preparing', 'Order #$id is now being prepared.');
    }
  }

  Future<void> markReady(String id) async {
    if (await _transition(id, OrderStatus.ready, 'Marked as ready')) {
      AppSnackbar.success('Order ready', 'Order #$id is ready.');
    }
  }

  Future<void> markCompleted(String id, {String? otp}) async {
    if (await _transition(id, OrderStatus.completed, 'Order completed',
        otp: otp)) {
      AppSnackbar.success('Order completed', 'Order #$id has been completed.');
    }
  }
}
