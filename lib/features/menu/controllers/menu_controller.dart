import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/network/api_exceptions.dart';
import '../../../core/widgets/app_confirmation_dialog.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../models/addon_model.dart';
import '../models/addon_request.dart';
import '../models/attribute_model.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/product_request.dart';
import '../models/review_model.dart';
import '../../../core/repositories/menu_repository.dart';

class KitchenMenuController extends GetxController {
  KitchenMenuController(this._repo);

  final MenuRepository _repo;

  static const int _pageSize = 25;

  // Categories & Attributes
  final categories = <CategoryModel>[].obs;
  final categoryChildren = <int, List<CategoryModel>>{}.obs;
  final attributes = <AttributeModel>[].obs;
  final isCategoriesLoading = false.obs;

  // Products
  final products = <ProductModel>[].obs;
  final isProductsLoading = false.obs;
  final isProductsLoadingMore = false.obs;
  final isProductSaving = false.obs;
  final productsError = RxnString();
  final hasMoreProducts = false.obs;
  final totalProducts = 0.obs;
  int _productsOffset = 1;
  final Set<int> _togglingProductIds = <int>{};

  // Product filters
  final selectedCategoryId = 'all'.obs;
  final selectedType = 'all'.obs; // 'all', 'veg', 'non_veg'
  final searchQuery = ''.obs;
  final searchController = TextEditingController();

  // Add-ons
  final addons = <AddonModel>[].obs;
  final isAddonsLoading = false.obs;
  final isAddonsLoadingMore = false.obs;
  final isAddonSaving = false.obs;
  final addonsError = RxnString();
  final hasMoreAddons = false.obs;
  final totalAddons = 0.obs;
  int _addonsOffset = 1;
  final Set<int> _togglingAddonIds = <int>{};

  // Reviews
  final reviews = <ReviewModel>[].obs;
  final isReviewsLoading = false.obs;
  final isReviewsLoadingMore = false.obs;
  final reviewsError = RxnString();
  final hasMoreReviews = false.obs;
  final totalReviews = 0.obs;
  final selectedReviewFoodId = RxnInt();
  int _reviewsOffset = 1;

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> loadInitialData() async {
    await Future.wait<void>([
      loadCategories(),
      loadAttributes(),
      loadProducts(),
      loadAddons(),
      loadReviews(),
    ]);
  }

  // ---------------------------------------------------------------------------
  // Categories & Attributes
  // ---------------------------------------------------------------------------

  Future<void> loadCategories({String? search}) async {
    isCategoriesLoading.value = true;
    try {
      final list = await _repo.fetchCategories(search: search);
      categories.assignAll(list);
    } on ApiException catch (e) {
      AppSnackbar.error('Categories failed', e.message);
    } catch (_) {
      AppSnackbar.error('Categories failed', 'Could not load categories.');
    } finally {
      isCategoriesLoading.value = false;
    }
  }

  Future<List<CategoryModel>> fetchCategoryChildren(
    int categoryId, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && categoryChildren.containsKey(categoryId)) {
      return categoryChildren[categoryId] ?? const <CategoryModel>[];
    }
    try {
      final children = await _repo.fetchCategoryChildren(categoryId);
      categoryChildren[categoryId] = children;
      categoryChildren.refresh();
      return children;
    } on ApiException catch (e) {
      AppSnackbar.error('Sub-categories failed', e.message);
      return const <CategoryModel>[];
    } catch (_) {
      return const <CategoryModel>[];
    }
  }

  Future<void> loadAttributes() async {
    try {
      final list = await _repo.fetchAttributes();
      attributes.assignAll(list);
    } catch (_) {
      // Non-blocking: attributes are only used for product variants.
    }
  }

  String categoryName(int? id) {
    if (id == null) return 'Uncategorized';
    final match = categories.where((c) => c.id == id);
    if (match.isNotEmpty) return match.first.name;
    for (final children in categoryChildren.values) {
      final child = children.where((c) => c.id == id);
      if (child.isNotEmpty) return child.first.name;
    }
    return 'Category #$id';
  }

  // ---------------------------------------------------------------------------
  // Products
  // ---------------------------------------------------------------------------

  Future<void> loadProducts({bool refresh = true}) async {
    if (refresh) {
      _productsOffset = 1;
      isProductsLoading.value = true;
      productsError.value = null;
    } else {
      if (isProductsLoadingMore.value || !hasMoreProducts.value) return;
      isProductsLoadingMore.value = true;
    }

    try {
      final query = searchQuery.value.trim();
      final res = query.isNotEmpty
          ? await _repo.searchProducts(
              name: query,
              categoryId: selectedCategoryId.value,
              type: selectedType.value,
              limit: _pageSize,
              offset: _productsOffset,
            )
          : await _repo.fetchProducts(
              categoryId: selectedCategoryId.value,
              type: selectedType.value,
              limit: _pageSize,
              offset: _productsOffset,
            );

      if (refresh) {
        products.assignAll(res.items);
      } else {
        products.addAll(res.items);
      }
      totalProducts.value = res.totalSize;
      hasMoreProducts.value = res.hasMore && res.items.isNotEmpty;
      if (res.items.isNotEmpty) _productsOffset++;
    } on ApiException catch (e) {
      if (refresh) {
        productsError.value = e.message;
        AppSnackbar.error('Menu load failed', e.message);
      } else {
        AppSnackbar.error('Load more failed', e.message);
      }
    } catch (_) {
      if (refresh) {
        productsError.value = 'Could not load menu items. Please try again.';
        AppSnackbar.error('Menu load failed', 'Please try again.');
      }
    } finally {
      isProductsLoading.value = false;
      isProductsLoadingMore.value = false;
    }
  }

  Future<void> loadMoreProducts() => loadProducts(refresh: false);

  Future<void> setCategoryFilter(String categoryId) async {
    if (selectedCategoryId.value == categoryId) return;
    selectedCategoryId.value = categoryId;
    await loadProducts();
  }

  Future<void> setTypeFilter(String type) async {
    if (selectedType.value == type) return;
    selectedType.value = type;
    await loadProducts();
  }

  Future<void> searchProducts(String query) async {
    searchQuery.value = query.trim();
    await loadProducts();
  }

  Future<void> clearSearch() async {
    searchController.clear();
    if (searchQuery.value.isEmpty) return;
    searchQuery.value = '';
    await loadProducts();
  }

  Future<ProductModel?> fetchProductDetails(int productId) async {
    try {
      return await _repo.fetchProductDetails(productId);
    } on ApiException catch (e) {
      AppSnackbar.error('Could not load item', e.message);
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> createProduct(ProductRequest request) async {
    isProductSaving.value = true;
    try {
      await _repo.createProduct(request);
      AppSnackbar.success('Created', 'Menu item added successfully.');
      await loadProducts();
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Create failed', e.message);
      return false;
    } catch (_) {
      AppSnackbar.error('Create failed', 'Could not create menu item.');
      return false;
    } finally {
      isProductSaving.value = false;
    }
  }

  Future<bool> updateProduct(int productId, ProductRequest request) async {
    isProductSaving.value = true;
    try {
      await _repo.updateProduct(productId, request);
      AppSnackbar.success('Updated', 'Menu item updated successfully.');
      await loadProducts();
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Update failed', e.message);
      return false;
    } catch (_) {
      AppSnackbar.error('Update failed', 'Could not update menu item.');
      return false;
    } finally {
      isProductSaving.value = false;
    }
  }

  Future<bool> toggleProductStatus(ProductModel product, bool active) async {
    if (_togglingProductIds.contains(product.id)) return false;
    final index = products.indexWhere((p) => p.id == product.id);
    final previousStatus = index != -1 ? products[index].status : product.status;
    final nextStatus = active ? 1 : 0;
    if (previousStatus == nextStatus) return true;

    _togglingProductIds.add(product.id);
    if (index != -1) {
      products[index] = products[index].copyWith(status: nextStatus);
    }

    try {
      await _repo.toggleProductStatus(product.id, nextStatus);
      return true;
    } on ApiException catch (e) {
      final revertIdx = products.indexWhere((p) => p.id == product.id);
      if (revertIdx != -1) {
        products[revertIdx] =
            products[revertIdx].copyWith(status: previousStatus);
      }
      AppSnackbar.error('Update failed', e.message);
      return false;
    } catch (_) {
      final revertIdx = products.indexWhere((p) => p.id == product.id);
      if (revertIdx != -1) {
        products[revertIdx] =
            products[revertIdx].copyWith(status: previousStatus);
      }
      AppSnackbar.error('Update failed', 'Could not update item status.');
      return false;
    } finally {
      _togglingProductIds.remove(product.id);
    }
  }

  Future<void> notifyProductAvailable(ProductModel product) async {
    final ok = await AppConfirmationDialog.show(
      title: 'Notify customers?',
      message:
          'Send a push notification that "${product.name}" is available now? (Rate limited to 5/min)',
      confirmText: 'Send Notification',
      icon: Icons.notifications_active_outlined,
    );
    if (!ok) return;
    isProductSaving.value = true;
    try {
      await _repo.notifyProductAvailable(product.id);
      AppSnackbar.success(
        'Notification sent',
        'Customers have been notified about ${product.name}.',
      );
    } on ApiException catch (e) {
      AppSnackbar.error('Notify failed', e.message);
    } catch (_) {
      AppSnackbar.error('Notify failed', 'Could not send notification.');
    } finally {
      isProductSaving.value = false;
    }
  }

  Future<void> deleteProduct(ProductModel product) async {
    final ok = await AppConfirmationDialog.show(
      title: 'Delete menu item?',
      message: 'Remove "${product.name}" permanently from your menu?',
      confirmText: 'Delete',
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!ok) return;
    isProductSaving.value = true;
    try {
      await _repo.deleteProduct(product.id);
      AppSnackbar.success('Deleted', '${product.name} removed.');
      await loadProducts();
    } on ApiException catch (e) {
      AppSnackbar.error('Delete failed', e.message);
    } catch (_) {
      AppSnackbar.error('Delete failed', 'Could not delete menu item.');
    } finally {
      isProductSaving.value = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Add-ons
  // ---------------------------------------------------------------------------

  Future<void> loadAddons({bool refresh = true}) async {
    if (refresh) {
      _addonsOffset = 1;
      isAddonsLoading.value = true;
      addonsError.value = null;
    } else {
      if (isAddonsLoadingMore.value || !hasMoreAddons.value) return;
      isAddonsLoadingMore.value = true;
    }

    try {
      final res = await _repo.fetchAddons(
        limit: _pageSize,
        offset: _addonsOffset,
      );
      if (refresh) {
        addons.assignAll(res.items);
      } else {
        addons.addAll(res.items);
      }
      totalAddons.value = res.totalSize;
      hasMoreAddons.value = res.hasMore && res.items.isNotEmpty;
      if (res.items.isNotEmpty) _addonsOffset++;
    } on ApiException catch (e) {
      if (refresh) {
        addonsError.value = e.message;
        AppSnackbar.error('Add-ons failed', e.message);
      }
    } catch (_) {
      if (refresh) {
        addonsError.value = 'Could not load add-ons. Please try again.';
      }
    } finally {
      isAddonsLoading.value = false;
      isAddonsLoadingMore.value = false;
    }
  }

  Future<void> loadMoreAddons() => loadAddons(refresh: false);

  Future<bool> createAddon(AddonRequest request) async {
    isAddonSaving.value = true;
    try {
      await _repo.createAddon(request);
      AppSnackbar.success('Created', 'Add-on added successfully.');
      await loadAddons();
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Create failed', e.message);
      return false;
    } catch (_) {
      AppSnackbar.error('Create failed', 'Could not create add-on.');
      return false;
    } finally {
      isAddonSaving.value = false;
    }
  }

  Future<bool> updateAddon(AddonRequest request) async {
    isAddonSaving.value = true;
    try {
      await _repo.updateAddon(request);
      AppSnackbar.success('Updated', 'Add-on updated successfully.');
      await loadAddons();
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Update failed', e.message);
      return false;
    } catch (_) {
      AppSnackbar.error('Update failed', 'Could not update add-on.');
      return false;
    } finally {
      isAddonSaving.value = false;
    }
  }

  Future<bool> toggleAddonStatus(AddonModel addon, bool active) async {
    if (_togglingAddonIds.contains(addon.id)) return false;
    final index = addons.indexWhere((a) => a.id == addon.id);
    final previousStatus = index != -1 ? addons[index].status : addon.status;
    final nextStatus = active ? 1 : 0;
    if (previousStatus == nextStatus) return true;

    _togglingAddonIds.add(addon.id);
    if (index != -1) {
      addons[index] = addons[index].copyWith(status: nextStatus);
    }

    try {
      await _repo.toggleAddonStatus(addon.id, nextStatus);
      return true;
    } on ApiException catch (e) {
      final revertIdx = addons.indexWhere((a) => a.id == addon.id);
      if (revertIdx != -1) {
        addons[revertIdx] = addons[revertIdx].copyWith(status: previousStatus);
      }
      AppSnackbar.error('Update failed', e.message);
      return false;
    } catch (_) {
      final revertIdx = addons.indexWhere((a) => a.id == addon.id);
      if (revertIdx != -1) {
        addons[revertIdx] = addons[revertIdx].copyWith(status: previousStatus);
      }
      AppSnackbar.error('Update failed', 'Could not update add-on status.');
      return false;
    } finally {
      _togglingAddonIds.remove(addon.id);
    }
  }

  Future<void> deleteAddon(AddonModel addon) async {
    final ok = await AppConfirmationDialog.show(
      title: 'Delete add-on?',
      message: 'Remove "${addon.name}" permanently?',
      confirmText: 'Delete',
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!ok) return;
    isAddonSaving.value = true;
    try {
      await _repo.deleteAddon(addon.id);
      AppSnackbar.success('Deleted', '${addon.name} removed.');
      await loadAddons();
    } on ApiException catch (e) {
      AppSnackbar.error('Delete failed', e.message);
    } catch (_) {
      AppSnackbar.error('Delete failed', 'Could not delete add-on.');
    } finally {
      isAddonSaving.value = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Reviews
  // ---------------------------------------------------------------------------

  Future<void> loadReviews({bool refresh = true, int? foodId}) async {
    if (foodId != null) {
      selectedReviewFoodId.value = foodId;
    }
    if (refresh) {
      _reviewsOffset = 1;
      isReviewsLoading.value = true;
      reviewsError.value = null;
    } else {
      if (isReviewsLoadingMore.value || !hasMoreReviews.value) return;
      isReviewsLoadingMore.value = true;
    }

    try {
      final fid = selectedReviewFoodId.value;
      final res = fid != null
          ? await _repo.fetchProductReviews(
              limit: _pageSize,
              offset: _reviewsOffset,
              foodId: fid,
            )
          : await _repo.fetchRestaurantReviews(
              limit: _pageSize,
              offset: _reviewsOffset,
            );
      if (refresh) {
        reviews.assignAll(res.items);
      } else {
        reviews.addAll(res.items);
      }
      totalReviews.value = res.totalSize;
      hasMoreReviews.value = res.hasMore && res.items.isNotEmpty;
      if (res.items.isNotEmpty) _reviewsOffset++;
    } on ApiException catch (e) {
      if (refresh) {
        reviewsError.value = e.message;
        AppSnackbar.error('Reviews failed', e.message);
      }
    } catch (_) {
      if (refresh) {
        reviewsError.value = 'Could not load reviews. Please try again.';
      }
    } finally {
      isReviewsLoading.value = false;
      isReviewsLoadingMore.value = false;
    }
  }

  Future<void> clearReviewFoodFilter() async {
    selectedReviewFoodId.value = null;
    await loadReviews(refresh: true);
  }

  Future<void> loadMoreReviews() => loadReviews(refresh: false);
}
