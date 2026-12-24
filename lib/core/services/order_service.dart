import 'package:burrfy_kitchen/features/orders/models/mark_orders_seen_request.dart';
import 'package:burrfy_kitchen/features/orders/models/order_invoice_model.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';
import 'package:burrfy_kitchen/features/orders/models/unseen_orders_count.dart';
import 'package:burrfy_kitchen/features/orders/models/update_order_status_request.dart';
import 'package:burrfy_kitchen/features/orders/models/update_payment_reference_request.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';
import '../network/api_response.dart';

/// Handles all Phase 2 Order & Alert API endpoints via [ApiClient].
class OrderService {
  const OrderService(this._client);

  final ApiClient _client;

  Future<ApiResponse<UnseenOrdersCount>> getUnseenOrders() {
    return _client.get<UnseenOrdersCount>(
      ApiEndpoints.unseenOrders,
      parser: UnseenOrdersCount.fromJson,
    );
  }

  Future<ApiResponse<void>> markOrdersSeen(MarkOrdersSeenRequest request) {
    return _client.post<void>(
      ApiEndpoints.markOrdersSeen,
      data: request.toJson(),
    );
  }

  Future<ApiResponse<PaginatedResponse<OrderModel>>> getCurrentOrders({
    String status = 'current',
    int limit = 25,
    int offset = 1,
  }) {
    return _client.get<PaginatedResponse<OrderModel>>(
      ApiEndpoints.currentOrders,
      queryParameters: <String, dynamic>{
        'status': status,
        'limit': limit,
        'offset': offset,
      },
      parser: (raw) => PaginatedResponse<OrderModel>.fromJson(
        raw,
        itemParser: OrderModel.fromJson,
        listKeys: const ['orders', 'data', 'items'],
      ),
    );
  }

  Future<ApiResponse<PaginatedResponse<OrderModel>>> getAllOrders({
    String status = 'all',
    int limit = 25,
    int offset = 1,
  }) {
    return _client.get<PaginatedResponse<OrderModel>>(
      ApiEndpoints.allOrders,
      queryParameters: <String, dynamic>{
        'status': status,
        'limit': limit,
        'offset': offset,
      },
      parser: (raw) => PaginatedResponse<OrderModel>.fromJson(
        raw,
        itemParser: OrderModel.fromJson,
        listKeys: const ['orders', 'data', 'items'],
      ),
    );
  }

  Future<ApiResponse<PaginatedResponse<OrderModel>>> getCompletedOrders({
    String status = 'all',
    int limit = 25,
    int offset = 1,
  }) {
    return _client.get<PaginatedResponse<OrderModel>>(
      ApiEndpoints.completedOrders,
      queryParameters: <String, dynamic>{
        'status': status,
        'limit': limit,
        'offset': offset,
      },
      parser: (raw) => PaginatedResponse<OrderModel>.fromJson(
        raw,
        itemParser: OrderModel.fromJson,
        listKeys: const ['orders', 'data', 'items'],
      ),
    );
  }

  Future<ApiResponse<PaginatedResponse<OrderModel>>> searchOrders({
    required String search,
    int limit = 25,
    int offset = 1,
  }) {
    return _client.get<PaginatedResponse<OrderModel>>(
      ApiEndpoints.searchOrders,
      queryParameters: <String, dynamic>{
        'search': search,
        'limit': limit,
        'offset': offset,
      },
      parser: (raw) => PaginatedResponse<OrderModel>.fromJson(
        raw,
        itemParser: OrderModel.fromJson,
        listKeys: const ['orders', 'data', 'items'],
      ),
    );
  }

  Future<ApiResponse<OrderModel>> getOrderDetails(dynamic orderId) {
    return _client.get<OrderModel>(
      ApiEndpoints.orderDetails(orderId),
      parser: _parseSingleOrder,
    );
  }

  Future<ApiResponse<OrderModel>> getOrderDetailsLegacy(dynamic orderId) {
    return _client.get<OrderModel>(
      ApiEndpoints.orderDetailsLegacy,
      queryParameters: <String, dynamic>{'order_id': orderId},
      parser: _parseSingleOrder,
    );
  }

  Future<ApiResponse<void>> updateOrderStatus(
    UpdateOrderStatusRequest request,
  ) {
    return _client.post<void>(
      ApiEndpoints.updateOrderStatus,
      data: <String, dynamic>{
        ...request.toJson(),
        '_method': 'PUT',
      },
    );
  }

  Future<ApiResponse<void>> updatePaymentReference(
    dynamic orderId,
    UpdatePaymentReferenceRequest request,
  ) {
    return _client.post<void>(
      ApiEndpoints.orderPaymentReference(orderId),
      data: <String, dynamic>{
        ...request.toJson(),
        '_method': 'PUT',
      },
    );
  }

  Future<ApiResponse<OrderInvoiceModel>> getOrderInvoice(dynamic orderId) {
    return _client.get<OrderInvoiceModel>(
      ApiEndpoints.orderInvoice(orderId),
      parser: OrderInvoiceModel.fromJson,
    );
  }

  OrderModel _parseSingleOrder(dynamic raw) {
    final map = raw is Map<String, dynamic>
        ? raw
        : Map<String, dynamic>.from(raw as Map);
    final inner = map['order'] is Map
        ? Map<String, dynamic>.from(map['order'] as Map)
        : map['data'] is Map
            ? Map<String, dynamic>.from(map['data'] as Map)
            : map;
    return OrderModel.fromJson(inner);
  }
}
