import 'package:get/get.dart';

import '../../../core/widgets/app_snackbar.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';

class OrdersController extends GetxController {
  OrdersController(this._repo);

  final OrderRepository _repo;

  final orders = <OrderModel>[].obs;
  final isLoading = true.obs;
  final selectedStatus = Rxn<OrderStatus>();
  final searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      orders.assignAll(await _repo.fetchOrders());
    } catch (e) {
      AppSnackbar.error('Could not load orders', 'Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  OrderModel? byId(String id) => orders.firstWhereOrNull((o) => o.id == id);

  int countOf(OrderStatus s) => orders.where((o) => o.status == s).length;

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
  }) async {
    final order = byId(id);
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
      final saved = await _repo.saveOrder(updated);
      final i = orders.indexWhere((o) => o.id == id);
      if (i != -1) orders[i] = saved;
      return true;
    } catch (e) {
      AppSnackbar.error('Update failed', 'Could not update order #$id.');
      return false;
    }
  }

  Future<void> acceptOrder(String id, int minutes) async {
    if (await _transition(id, OrderStatus.accepted,
        'Order accepted · ready in $minutes min',
        prep: minutes)) {
      AppSnackbar.success(
          'Order accepted', 'Order #$id will be ready in $minutes minutes.');
    }
  }

  Future<void> rejectOrder(String id, String reason) async {
    if (await _transition(
        id, OrderStatus.cancelled, 'Order rejected · $reason',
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

  Future<void> markCompleted(String id) async {
    if (await _transition(id, OrderStatus.completed, 'Order completed')) {
      AppSnackbar.success('Order completed', 'Order #$id has been completed.');
    }
  }
}
