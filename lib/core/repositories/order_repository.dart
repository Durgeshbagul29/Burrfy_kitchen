import '../network/api_response.dart';
import 'package:burrfy_kitchen/features/orders/models/mark_orders_seen_request.dart';
import 'package:burrfy_kitchen/features/orders/models/order_invoice_model.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';
import 'package:burrfy_kitchen/features/orders/models/order_tab_counts.dart';
import 'package:burrfy_kitchen/features/orders/models/unseen_orders_count.dart';
import 'package:burrfy_kitchen/features/orders/models/update_order_status_request.dart';
import 'package:burrfy_kitchen/features/orders/models/update_payment_reference_request.dart';
import '../services/order_service.dart';

class OrdersPageResult {
  const OrdersPageResult({
    required this.page,
    this.tabCounts,
  });

  final PaginatedResponse<OrderModel> page;
  final OrderTabCounts? tabCounts;
}

abstract class OrderRepository {
  Future<OrdersPageResult> fetchOrdersPage({
    String status = 'all',
    int limit = 15,
    int offset = 1,
  });
  Future<List<OrderModel>> fetchOrders({
    String status = 'all',
    int limit = 25,
    int offset = 1,
  });
  Future<List<OrderModel>> fetchCurrentOrders({
    String status = 'current',
    int limit = 25,
    int offset = 1,
  });
  Future<List<OrderModel>> fetchCompletedOrders({
    String status = 'all',
    int limit = 25,
    int offset = 1,
  });
  Future<UnseenOrdersCount> fetchUnseenOrders();
  Future<void> markOrdersSeen(List<int> orderIds);
  Future<PaginatedResponse<OrderModel>> searchOrdersPage(
    String query, {
    int limit = 10,
    int offset = 1,
  });
  Future<List<OrderModel>> searchOrders(
    String query, {
    int limit = 25,
    int offset = 1,
  });
  Future<OrderModel> fetchOrderDetails(String id);
  Future<OrderModel> saveOrder(OrderModel order, {String? otp});
  Future<void> updatePaymentReference(String id, String transactionReference);
  Future<OrderInvoiceModel> fetchOrderInvoice(String id);
}

class ApiOrderRepository implements OrderRepository {
  ApiOrderRepository(this._service);

  final OrderService _service;

  @override
  Future<OrdersPageResult> fetchOrdersPage({
    String status = 'all',
    int limit = 15,
    int offset = 1,
  }) async {
    final res = await _service.getAllOrders(
      status: status,
      limit: limit,
      offset: offset,
    );
    final raw = res.raw;
    OrderTabCounts? tabCounts;
    if (raw is Map && raw['tab_counts'] is Map) {
      tabCounts = OrderTabCounts.fromJson(raw['tab_counts']);
    }
    return OrdersPageResult(
      page: res.data ??
          PaginatedResponse<OrderModel>(
            items: const <OrderModel>[],
            limit: limit,
            offset: offset,
          ),
      tabCounts: tabCounts,
    );
  }

  @override
  Future<List<OrderModel>> fetchOrders({
    String status = 'all',
    int limit = 25,
    int offset = 1,
  }) async {
    final res = await fetchOrdersPage(
      status: status,
      limit: limit,
      offset: offset,
    );
    return res.page.items;
  }

  @override
  Future<List<OrderModel>> fetchCurrentOrders({
    String status = 'current',
    int limit = 25,
    int offset = 1,
  }) async {
    final res = await _service.getCurrentOrders(
      status: status,
      limit: limit,
      offset: offset,
    );
    return res.data?.items ?? const <OrderModel>[];
  }

  @override
  Future<List<OrderModel>> fetchCompletedOrders({
    String status = 'all',
    int limit = 25,
    int offset = 1,
  }) async {
    final res = await _service.getCompletedOrders(
      status: status,
      limit: limit,
      offset: offset,
    );
    return res.data?.items ?? const <OrderModel>[];
  }

  @override
  Future<UnseenOrdersCount> fetchUnseenOrders() async {
    final res = await _service.getUnseenOrders();
    return res.data ?? const UnseenOrdersCount();
  }

  @override
  Future<void> markOrdersSeen(List<int> orderIds) async {
    await _service.markOrdersSeen(MarkOrdersSeenRequest(orderIds: orderIds));
  }

  @override
  Future<PaginatedResponse<OrderModel>> searchOrdersPage(
    String query, {
    int limit = 10,
    int offset = 1,
  }) async {
    final res = await _service.searchOrders(
      search: query,
      limit: limit,
      offset: offset,
    );
    return res.data ??
        PaginatedResponse<OrderModel>(
          items: const <OrderModel>[],
          limit: limit,
          offset: offset,
        );
  }

  @override
  Future<List<OrderModel>> searchOrders(
    String query, {
    int limit = 25,
    int offset = 1,
  }) async {
    final page = await searchOrdersPage(
      query,
      limit: limit,
      offset: offset,
    );
    return page.items;
  }

  @override
  Future<OrderModel> fetchOrderDetails(String id) async {
    final res = await _service.getOrderDetails(id);
    return res.data!;
  }

  @override
  Future<OrderModel> saveOrder(OrderModel order, {String? otp}) async {
    final numericId = int.tryParse(order.id) ?? 0;
    await _service.updateOrderStatus(
      UpdateOrderStatusRequest(
        orderId: numericId,
        status: OrderModel.toApiStatus(order.status),
        processingTime: order.prepMinutes,
        reason: order.rejectionReason,
        otp: otp,
      ),
    );
    return order;
  }

  @override
  Future<void> updatePaymentReference(
    String id,
    String transactionReference,
  ) async {
    await _service.updatePaymentReference(
      id,
      UpdatePaymentReferenceRequest(
        transactionReference: transactionReference,
      ),
    );
  }

  @override
  Future<OrderInvoiceModel> fetchOrderInvoice(String id) async {
    final res = await _service.getOrderInvoice(id);
    return res.data!;
  }
}
