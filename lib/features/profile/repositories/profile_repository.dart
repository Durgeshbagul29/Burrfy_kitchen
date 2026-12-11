import '../../../core/services/mock_data_service.dart';
import '../../../data/mock/mock_restaurant_profile.dart';
import '../models/restaurant_profile.dart';

abstract class ProfileRepository {
  Future<RestaurantProfile> fetchProfile();
  Future<RestaurantProfile> saveProfile(RestaurantProfile profile);
}

class MockProfileRepository implements ProfileRepository {
  RestaurantProfile _profile = buildMockProfile();

  @override
  Future<RestaurantProfile> fetchProfile() async {
    await MockDataService.delay();
    return _profile;
  }

  @override
  Future<RestaurantProfile> saveProfile(RestaurantProfile profile) async {
    await MockDataService.delay();
    _profile = profile;
    return _profile;
  }
}
