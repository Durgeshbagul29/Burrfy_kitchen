import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_filter_bar.dart';
import '../../../../controllers/menu_controller.dart';
import '../../../../models/product_model.dart';
import '../../widgets/menu_pagination_footer.dart';
import 'widgets/items_shimmer.dart';
import 'widgets/product_card.dart';

class ItemsTab extends StatelessWidget {
  const ItemsTab({
    super.key,
    required this.controller,
    required this.scrollController,
    required this.onCreateProduct,
    required this.onEditProduct,
    required this.onOpenProductDetails,
  });

  final KitchenMenuController controller;
  final ScrollController scrollController;
  final VoidCallback onCreateProduct;
  final ValueChanged<ProductModel> onEditProduct;
  final ValueChanged<ProductModel> onOpenProductDetails;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final pad = ResponsiveHelper.isMobile(context) ? AppSizes.md : AppSizes.lg;
    const typeValues = ['all', 'veg', 'non_veg'];
    const typeLabels = ['All', 'Veg', 'Non-Veg'];

    return RefreshIndicator(
      onRefresh: c.loadProducts,
      child: SingleChildScrollView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(pad),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Obx(
                  () => TextFormField(
                    controller: c.searchController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search by dish name...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: AppSizes.iconMd - AppSizes.xs,
                      ),
                      suffixIcon: c.searchQuery.value.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: c.clearSearch,
                            )
                          : null,
                    ),
                    onFieldSubmitted: c.searchProducts,
                    onChanged: (v) {
                      if (v.trim().isEmpty && c.searchQuery.value.isNotEmpty) {
                        c.clearSearch();
                      }
                    },
                  ),
                ),
                const SizedBox(height: AppSizes.sm),
                Obx(
                  () => AppFilterBar(
                    labels: typeLabels,
                    selectedIndex: typeValues
                        .indexOf(c.selectedType.value)
                        .clamp(0, typeValues.length - 1),
                    onSelected: (i) => c.setTypeFilter(typeValues[i]),
                  ),
                ),
                const SizedBox(height: AppSizes.sm),
                Obx(() {
                  final cats = c.categories;
                  if (cats.isEmpty) return const SizedBox.shrink();
                  final labels = ['All Categories', ...cats.map((e) => e.name)];
                  final ids = ['all', ...cats.map((e) => e.id.toString())];
                  final selectedIdx =
                      ids.indexOf(c.selectedCategoryId.value);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.md),
                    child: AppFilterBar(
                      labels: labels,
                      selectedIndex: selectedIdx < 0 ? 0 : selectedIdx,
                      onSelected: (i) => c.setCategoryFilter(ids[i]),
                    ),
                  );
                }),
                Obx(() {
                  if (c.isProductsLoading.value) {
                    return const ItemsShimmer();
                  }
                  final error = c.productsError.value;
                  if (error != null && c.products.isEmpty) {
                    return AppEmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'Could not load menu items',
                      message: error,
                      action: AppButton(
                        label: 'Retry',
                        icon: Icons.refresh_rounded,
                        onPressed: c.loadProducts,
                      ),
                    );
                  }
                  if (c.products.isEmpty) {
                    return AppEmptyState(
                      icon: Icons.restaurant_menu_outlined,
                      title: 'No menu items yet',
                      message:
                          'Add dishes to your kitchen menu or adjust your filters.',
                      action: AppButton(
                        label: 'Create Item',
                        icon: Icons.add_rounded,
                        onPressed: onCreateProduct,
                      ),
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ResponsiveWrap(
                        minItemWidth: AppSizes.imgLg * 3,
                        maxColumns: 3,
                        children: [
                          for (final p in c.products)
                            ProductCard(
                              product: p,
                              categoryName: c.categoryName(p.categoryId),
                              onTap: () => onOpenProductDetails(p),
                              onEdit: () => onEditProduct(p),
                              onToggleStatus: (v) =>
                                  c.toggleProductStatus(p, v),
                              onNotify: () => c.notifyProductAvailable(p),
                              onDelete: () => c.deleteProduct(p),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.md),
                      MenuPaginationFooter(
                        isLoadingMore: c.isProductsLoadingMore.value,
                        hasMore: c.hasMoreProducts.value,
                        count: c.products.length,
                        total: c.totalProducts.value,
                        noun: 'item',
                        onLoadMore: c.loadMoreProducts,
                      ),
                      const SizedBox(height: AppSizes.xl * 2),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
