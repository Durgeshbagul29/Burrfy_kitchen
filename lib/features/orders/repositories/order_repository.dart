import '../../../core/services/mock_data_service.dart';
import '../../../data/mock/mock_orders.dart';
import '../models/order_model.dart';

/// Swap [MockOrderRepository] for an API-backed implementation later.
abstract class OrderRepository {
  Future<List<OrderModel>> fetchOrders();
  Future<OrderModel> saveOrder(OrderModel order);
}

class MockOrderRepository implements OrderRepository {
  final List<OrderModel> _orders = buildMockOrders();

  @override
  Future<List<OrderModel>> fetchOrders() async {
    await MockDataService.delay();
    return List.of(_orders);
  }

  @override
  Future<OrderModel> saveOrder(OrderModel order) async {
    await MockDataService.shortDelay();
    final i = _orders.indexWhere((o) => o.id == order.id);
    if (i == -1) throw Exception('Order ${order.id} not found');
    _orders[i] = order;
    return order;
  }
}
