import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../controllers/orders_controller.dart';
import '../repositories/order_repository.dart';
import '../services/order_service.dart';

class OrdersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrderService>(
      () => OrderService(Get.find<ApiClient>()),
      fenix: true,
    );
    Get.lazyPut<OrderRepository>(
      () => ApiOrderRepository(Get.find<OrderService>()),
      fenix: true,
    );
    Get.lazyPut<OrdersController>(() => OrdersController(Get.find()),
        fenix: true);
  }
}
