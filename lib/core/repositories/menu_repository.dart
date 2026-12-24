import '../network/api_response.dart';
import '../../features/menu/models/addon_model.dart';
import '../../features/menu/models/addon_request.dart';
import '../../features/menu/models/attribute_model.dart';
import '../../features/menu/models/category_model.dart';
import '../../features/menu/models/product_model.dart';
import '../../features/menu/models/product_request.dart';
import '../../features/menu/models/review_model.dart';
import '../services/menu_service.dart';

abstract class MenuRepository {
  Future<List<CategoryModel>> fetchCategories({String? search});
  Future<List<CategoryModel>> fetchCategoryChildren(int categoryId);
  Future<List<AttributeModel>> fetchAttributes({bool useVendorEndpoint = false});
  Future<PaginatedResponse<ProductModel>> fetchProducts({
    String categoryId = 'all',
    String type = 'all',
    int limit = 25,
    int offset = 1,
  });
  Future<PaginatedResponse<ProductModel>> searchProducts({
    required String name,
    String? categoryId,
    String type = 'all',
    int limit = 25,
    int offset = 1,
  });
  Future<ProductModel> createProduct(ProductRequest request);
  Future<ProductModel> fetchProductDetails(int productId);
  Future<ProductModel> updateProduct(int productId, ProductRequest request);
  Future<void> toggleProductStatus(int productId, int status);
  Future<void> notifyProductAvailable(int productId);
  Future<void> deleteProduct(int productId);
  Future<PaginatedResponse<AddonModel>> fetchAddons({
    int limit = 25,
    int offset = 1,
    bool useVendorEndpoint = false,
  });
  Future<void> createAddon(AddonRequest request,
      {bool useVendorEndpoint = false});
  Future<void> updateAddon(AddonRequest request,
      {bool useVendorEndpoint = false});
  Future<void> toggleAddonStatus(
    int addonId,
    int status, {
    bool useVendorEndpoint = false,
  });
  Future<void> deleteAddon(int addonId, {bool useVendorEndpoint = false});
  Future<PaginatedResponse<ReviewModel>> fetchProductReviews({
    int limit = 25,
    int offset = 1,
    int? foodId,
    bool useVendorEndpoint = false,
  });
  Future<PaginatedResponse<ReviewModel>> fetchRestaurantReviews({
    int limit = 25,
    int offset = 1,
  });
}

class ApiMenuRepository implements MenuRepository {
  ApiMenuRepository(this._service);

  final MenuService _service;

  @override
  Future<List<CategoryModel>> fetchCategories({String? search}) async {
    final res = await _service.getCategories(search: search);
    return res.data ?? const <CategoryModel>[];
  }

  @override
  Future<List<CategoryModel>> fetchCategoryChildren(int categoryId) async {
    final res = await _service.getCategoryChildren(categoryId);
    return res.data ?? const <CategoryModel>[];
  }

  @override
  Future<List<AttributeModel>> fetchAttributes({
    bool useVendorEndpoint = false,
  }) async {
    final res = await _service.getAttributes(
      useVendorEndpoint: useVendorEndpoint,
    );
    return res.data ?? const <AttributeModel>[];
  }

  @override
  Future<PaginatedResponse<ProductModel>> fetchProducts({
    String categoryId = 'all',
    String type = 'all',
    int limit = 25,
    int offset = 1,
  }) async {
    final res = await _service.getProducts(
      categoryId: categoryId,
      type: type,
      limit: limit,
      offset: offset,
    );
    return res.data ?? const PaginatedResponse<ProductModel>(items: []);
  }

  @override
  Future<PaginatedResponse<ProductModel>> searchProducts({
    required String name,
    String? categoryId,
    String type = 'all',
    int limit = 25,
    int offset = 1,
  }) async {
    final res = await _service.searchProducts(
      name: name,
      categoryId: categoryId,
      type: type,
      limit: limit,
      offset: offset,
    );
    return res.data ?? const PaginatedResponse<ProductModel>(items: []);
  }

  @override
  Future<ProductModel> createProduct(ProductRequest request) async {
    final res = await _service.createProduct(request);
    return res.data!;
  }

  @override
  Future<ProductModel> fetchProductDetails(int productId) async {
    final res = await _service.getProductDetails(productId);
    return res.data!;
  }

  @override
  Future<ProductModel> updateProduct(
    int productId,
    ProductRequest request,
  ) async {
    final res = await _service.updateProductMultipart(productId, request);
    return res.data!;
  }

  @override
  Future<void> toggleProductStatus(int productId, int status) async {
    await _service.toggleProductStatusLegacy(productId, status);
  }

  @override
  Future<void> notifyProductAvailable(int productId) async {
    await _service.notifyProductAvailable(productId);
  }

  @override
  Future<void> deleteProduct(int productId) async {
    await _service.deleteProduct(productId);
  }

  @override
  Future<PaginatedResponse<AddonModel>> fetchAddons({
    int limit = 25,
    int offset = 1,
    bool useVendorEndpoint = false,
  }) async {
    final res = await _service.getAddons(
      limit: limit,
      offset: offset,
      useVendorEndpoint: useVendorEndpoint,
    );
    return res.data ?? const PaginatedResponse<AddonModel>(items: []);
  }

  @override
  Future<void> createAddon(
    AddonRequest request, {
    bool useVendorEndpoint = false,
  }) async {
    await _service.createAddon(request, useVendorEndpoint: useVendorEndpoint);
  }

  @override
  Future<void> updateAddon(
    AddonRequest request, {
    bool useVendorEndpoint = false,
  }) async {
    await _service.updateAddon(request, useVendorEndpoint: useVendorEndpoint);
  }

  @override
  Future<void> toggleAddonStatus(
    int addonId,
    int status, {
    bool useVendorEndpoint = false,
  }) async {
    await _service.toggleAddonStatus(
      addonId,
      status,
      useVendorEndpoint: useVendorEndpoint,
    );
  }

  @override
  Future<void> deleteAddon(
    int addonId, {
    bool useVendorEndpoint = false,
  }) async {
    await _service.deleteAddon(addonId, useVendorEndpoint: useVendorEndpoint);
  }

  @override
  Future<PaginatedResponse<ReviewModel>> fetchProductReviews({
    int limit = 25,
    int offset = 1,
    int? foodId,
    bool useVendorEndpoint = false,
  }) async {
    final res = await _service.getProductReviews(
      limit: limit,
      offset: offset,
      foodId: foodId,
      useVendorEndpoint: useVendorEndpoint,
    );
    return res.data ?? const PaginatedResponse<ReviewModel>(items: []);
  }

  @override
  Future<PaginatedResponse<ReviewModel>> fetchRestaurantReviews({
    int limit = 25,
    int offset = 1,
  }) async {
    final res = await _service.getRestaurantReviews(
      limit: limit,
      offset: offset,
    );
    return res.data ?? const PaginatedResponse<ReviewModel>(items: []);
  }
}
