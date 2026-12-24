import '../../features/menu/models/addon_model.dart';
import '../../features/menu/models/addon_request.dart';
import '../../features/menu/models/attribute_model.dart';
import '../../features/menu/models/category_model.dart';
import '../../features/menu/models/product_model.dart';
import '../../features/menu/models/product_request.dart';
import '../../features/menu/models/review_model.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';
import '../network/api_response.dart';

/// Handles all Phase 3 Menu API endpoints via [ApiClient].
class MenuService {
  const MenuService(this._client);

  final ApiClient _client;

  // Categories & Attributes
  Future<ApiResponse<List<CategoryModel>>> getCategories({String? search}) {
    return _client.get<List<CategoryModel>>(
      ApiEndpoints.categories,
      queryParameters: (search != null && search.trim().isNotEmpty)
          ? <String, dynamic>{'search': search.trim()}
          : null,
      parser: (raw) => PaginatedResponse<CategoryModel>.fromJson(
        raw,
        itemParser: CategoryModel.fromJson,
        listKeys: const ['categories', 'data', 'items'],
      ).items,
    );
  }

  Future<ApiResponse<List<CategoryModel>>> getCategoryChildren(
    dynamic categoryId,
  ) {
    return _client.get<List<CategoryModel>>(
      ApiEndpoints.categoryChildren(categoryId),
      parser: (raw) => PaginatedResponse<CategoryModel>.fromJson(
        raw,
        itemParser: CategoryModel.fromJson,
        listKeys: const ['categories', 'data', 'items'],
      ).items,
    );
  }

  Future<ApiResponse<List<AttributeModel>>> getAttributes({
    bool useVendorEndpoint = false,
  }) {
    return _client.get<List<AttributeModel>>(
      useVendorEndpoint ? ApiEndpoints.vendorAttributes : ApiEndpoints.attributes,
      parser: (raw) => PaginatedResponse<AttributeModel>.fromJson(
        raw,
        itemParser: AttributeModel.fromJson,
        listKeys: const ['attributes', 'data', 'items'],
      ).items,
    );
  }

  // Products
  Future<ApiResponse<PaginatedResponse<ProductModel>>> getProducts({
    String categoryId = 'all',
    String type = 'all',
    int limit = 25,
    int offset = 1,
  }) {
    return _client.get<PaginatedResponse<ProductModel>>(
      ApiEndpoints.productsList,
      queryParameters: <String, dynamic>{
        'category_id': categoryId,
        'type': type,
        'limit': limit,
        'offset': offset,
      },
      parser: (raw) => PaginatedResponse<ProductModel>.fromJson(
        raw,
        itemParser: ProductModel.fromJson,
        listKeys: const ['products', 'foods', 'data', 'items'],
      ),
    );
  }

  Future<ApiResponse<PaginatedResponse<ProductModel>>> searchProducts({
    required String name,
    String? categoryId,
    String type = 'all',
    int limit = 25,
    int offset = 1,
  }) {
    return _client.post<PaginatedResponse<ProductModel>>(
      ApiEndpoints.searchProducts,
      data: <String, dynamic>{
        'name': name,
        if (categoryId != null && categoryId != 'all')
          'category_id': categoryId,
        'type': type,
        'limit': limit,
        'offset': offset,
      },
      parser: (raw) => PaginatedResponse<ProductModel>.fromJson(
        raw,
        itemParser: ProductModel.fromJson,
        listKeys: const ['products', 'foods', 'data', 'items'],
      ),
    );
  }

  Future<ApiResponse<ProductModel>> createProduct(ProductRequest request) {
    return _client.uploadMultipart<ProductModel>(
      ApiEndpoints.storeProduct,
      fields: request.toFormFields(),
      filePaths: request.imagePath != null
          ? <String, String>{'image': request.imagePath!}
          : null,
      parser: _parseProduct,
    );
  }

  Future<ApiResponse<ProductModel>> getProductDetails(dynamic productId) {
    return _client.get<ProductModel>(
      ApiEndpoints.productDetails(productId),
      parser: _parseProduct,
    );
  }

  Future<ApiResponse<ProductModel>> updateProductMultipart(
    dynamic productId,
    ProductRequest request,
  ) {
    return _client.uploadMultipart<ProductModel>(
      ApiEndpoints.updateProduct(productId),
      fields: request.toFormFields(),
      filePaths: request.imagePath != null
          ? <String, String>{'image': request.imagePath!}
          : null,
      parser: _parseProduct,
    );
  }

  Future<ApiResponse<ProductModel>> updateProductLegacy(
    ProductRequest request,
  ) {
    return _client.post<ProductModel>(
      ApiEndpoints.updateProductLegacy,
      data: <String, dynamic>{
        ...request.toJson(),
        '_method': 'PUT',
      },
      parser: _parseProduct,
    );
  }

  Future<ApiResponse<void>> toggleProductStatus(
    dynamic productId,
    int status,
  ) {
    return _client.post<void>(
      ApiEndpoints.toggleProductStatus(productId),
      data: <String, dynamic>{
        'status': status,
        '_method': 'PATCH',
      },
    );
  }

  Future<ApiResponse<void>> toggleProductStatusLegacy(
    dynamic productId,
    int status,
  ) {
    return _client.get<void>(
      ApiEndpoints.toggleProductStatusLegacy,
      queryParameters: <String, dynamic>{
        'id': productId,
        'status': status,
      },
    );
  }

  Future<ApiResponse<void>> notifyProductAvailable(dynamic productId) {
    return _client.post<void>(ApiEndpoints.notifyProductAvailable(productId));
  }

  Future<ApiResponse<void>> deleteProduct(dynamic productId) {
    return _client.post<void>(
      ApiEndpoints.deleteProduct(productId),
      data: const <String, dynamic>{'_method': 'DELETE'},
    );
  }

  Future<ApiResponse<void>> deleteProductLegacy(dynamic productId) {
    return _client.post<void>(
      ApiEndpoints.deleteProductLegacy,
      queryParameters: <String, dynamic>{'id': productId},
      data: const <String, dynamic>{'_method': 'DELETE'},
    );
  }

  // Add-ons (Kitchen & Vendor)
  Future<ApiResponse<PaginatedResponse<AddonModel>>> getAddons({
    int limit = 25,
    int offset = 1,
    bool useVendorEndpoint = false,
  }) {
    return _client.get<PaginatedResponse<AddonModel>>(
      useVendorEndpoint ? ApiEndpoints.vendorAddons : ApiEndpoints.addons,
      queryParameters: useVendorEndpoint
          ? null
          : <String, dynamic>{'limit': limit, 'offset': offset},
      parser: (raw) => PaginatedResponse<AddonModel>.fromJson(
        raw,
        itemParser: AddonModel.fromJson,
        listKeys: const ['addons', 'add_ons', 'data', 'items'],
      ),
    );
  }

  Future<ApiResponse<void>> createAddon(
    AddonRequest request, {
    bool useVendorEndpoint = false,
  }) {
    return _client.post<void>(
      useVendorEndpoint
          ? ApiEndpoints.vendorStoreAddon
          : ApiEndpoints.storeAddon,
      data: request.toJson(),
    );
  }

  Future<ApiResponse<void>> updateAddon(
    AddonRequest request, {
    bool useVendorEndpoint = false,
  }) {
    return _client.post<void>(
      useVendorEndpoint
          ? ApiEndpoints.vendorUpdateAddon
          : ApiEndpoints.updateAddon,
      data: <String, dynamic>{
        ...request.toJson(),
        '_method': 'PUT',
      },
    );
  }

  Future<ApiResponse<void>> toggleAddonStatus(
    dynamic addonId,
    int status, {
    bool useVendorEndpoint = false,
  }) {
    return _client.get<void>(
      useVendorEndpoint
          ? ApiEndpoints.vendorToggleAddonStatus
          : ApiEndpoints.toggleAddonStatus,
      queryParameters: <String, dynamic>{'id': addonId, 'status': status},
    );
  }

  Future<ApiResponse<void>> deleteAddon(
    dynamic addonId, {
    bool useVendorEndpoint = false,
  }) {
    return _client.post<void>(
      useVendorEndpoint
          ? ApiEndpoints.vendorDeleteAddon
          : ApiEndpoints.deleteAddon,
      queryParameters: <String, dynamic>{'id': addonId},
      data: const <String, dynamic>{'_method': 'DELETE'},
    );
  }

  // Reviews
  Future<ApiResponse<PaginatedResponse<ReviewModel>>> getProductReviews({
    int limit = 25,
    int offset = 1,
    int? foodId,
    bool useVendorEndpoint = false,
  }) {
    return _client.get<PaginatedResponse<ReviewModel>>(
      useVendorEndpoint
          ? ApiEndpoints.vendorProductReviews
          : ApiEndpoints.productReviews,
      queryParameters: useVendorEndpoint
          ? null
          : <String, dynamic>{
              'limit': limit,
              'offset': offset,
              if (foodId != null) 'food_id': foodId,
            },
      parser: (raw) => PaginatedResponse<ReviewModel>.fromJson(
        raw,
        itemParser: ReviewModel.fromJson,
        listKeys: const ['reviews', 'data', 'items'],
      ),
    );
  }

  Future<ApiResponse<PaginatedResponse<ReviewModel>>> getRestaurantReviews({
    int limit = 25,
    int offset = 1,
  }) {
    return _client.get<PaginatedResponse<ReviewModel>>(
      ApiEndpoints.restaurantReviews,
      queryParameters: <String, dynamic>{'limit': limit, 'offset': offset},
      parser: (raw) => PaginatedResponse<ReviewModel>.fromJson(
        raw,
        itemParser: ReviewModel.fromJson,
        listKeys: const ['reviews', 'data', 'items'],
      ),
    );
  }

  ProductModel _parseProduct(dynamic raw) {
    final map = raw is Map<String, dynamic>
        ? raw
        : Map<String, dynamic>.from(raw as Map);
    final inner = map['product'] is Map
        ? Map<String, dynamic>.from(map['product'] as Map)
        : map['data'] is Map
            ? Map<String, dynamic>.from(map['data'] as Map)
            : map;
    return ProductModel.fromJson(inner);
  }
}
