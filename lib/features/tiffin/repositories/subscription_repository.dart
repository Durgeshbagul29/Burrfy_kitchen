import '../../../core/services/mock_data_service.dart';
import '../../../data/mock/mock_tiffins.dart';
import '../models/subscription_model.dart';

abstract class SubscriptionRepository {
  Future<List<SubscriptionModel>> fetchSubscriptions();
  Future<SubscriptionModel> save(SubscriptionModel subscription);
}

class MockSubscriptionRepository implements SubscriptionRepository {
  final List<SubscriptionModel> _items = buildMockSubscriptions();

  @override
  Future<List<SubscriptionModel>> fetchSubscriptions() async {
    await MockDataService.delay();
    return List.of(_items);
  }

  @override
  Future<SubscriptionModel> save(SubscriptionModel subscription) async {
    await MockDataService.shortDelay();
    final i = _items.indexWhere((s) => s.id == subscription.id);
    if (i == -1) throw Exception('Subscription not found');
    _items[i] = subscription;
    return subscription;
  }
}
