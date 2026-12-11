import 'package:get/get.dart';

import '../controllers/orders_controller.dart';
import '../repositories/order_repository.dart';

class OrdersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrderRepository>(() => MockOrderRepository(), fenix: true);
    Get.lazyPut<OrdersController>(() => OrdersController(Get.find()),
        fenix: true);
  }
}
