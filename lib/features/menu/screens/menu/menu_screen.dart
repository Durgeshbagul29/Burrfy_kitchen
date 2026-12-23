import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import '../../controllers/menu_controller.dart';
import '../../models/addon_model.dart';
import '../../models/product_model.dart';
import 'tabs/addons/addons_tab.dart';
import 'tabs/addons/widgets/addon_form_sheet.dart';
import 'tabs/items/items_tab.dart';
import 'tabs/items/widgets/product_details_sheet.dart';
import 'tabs/items/widgets/product_form_sheet.dart';
import 'tabs/reviews/reviews_tab.dart';
import 'widgets/categories_sheet.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  late final KitchenMenuController c;
  late final TabController _tabController;
  late final ScrollController _productsScroll;
  late final ScrollController _addonsScroll;
  late final ScrollController _reviewsScroll;

  @override
  void initState() {
    super.initState();
    c = Get.find<KitchenMenuController>();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(() {
        if (mounted) setState(() {});
      });
    _productsScroll = ScrollController()..addListener(_onProductsScroll);
    _addonsScroll = ScrollController()..addListener(_onAddonsScroll);
    _reviewsScroll = ScrollController()..addListener(_onReviewsScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      c.loadInitialData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _productsScroll
      ..removeListener(_onProductsScroll)
      ..dispose();
    _addonsScroll
      ..removeListener(_onAddonsScroll)
      ..dispose();
    _reviewsScroll
      ..removeListener(_onReviewsScroll)
      ..dispose();
    super.dispose();
  }

  void _onProductsScroll() {
    if (!_productsScroll.hasClients) return;
    if (_productsScroll.position.pixels >=
        _productsScroll.position.maxScrollExtent - 250) {
      c.loadMoreProducts();
    }
  }

  void _onAddonsScroll() {
    if (!_addonsScroll.hasClients) return;
    if (_addonsScroll.position.pixels >=
        _addonsScroll.position.maxScrollExtent - 250) {
      c.loadMoreAddons();
    }
  }

  void _onReviewsScroll() {
    if (!_reviewsScroll.hasClients) return;
    if (_reviewsScroll.position.pixels >=
        _reviewsScroll.position.maxScrollExtent - 250) {
      c.loadMoreReviews();
    }
  }

  Future<void> _openCreateProduct() async {
    if (c.categories.isEmpty) await c.loadCategories();
    if (!mounted) return;
    await ProductFormSheet.show(context, controller: c);
  }

  Future<void> _openEditProduct(ProductModel product) async {
    if (c.categories.isEmpty) await c.loadCategories();
    final fresh = await c.fetchProductDetails(product.id) ?? product;
    if (!mounted) return;
    await ProductFormSheet.show(context, controller: c, existing: fresh);
  }

  Future<void> _openProductDetails(ProductModel product) async {
    final fresh = await c.fetchProductDetails(product.id) ?? product;
    if (!mounted) return;
    await ProductDetailsSheet.show(
      context,
      product: fresh,
      categoryName: c.categoryName(fresh.categoryId),
      onEdit: () => _openEditProduct(fresh),
      onNotify: () => c.notifyProductAvailable(fresh),
      onDelete: () => c.deleteProduct(fresh),
    );
  }

  Future<void> _openCreateAddon() async {
    await AddonFormSheet.show(context, controller: c);
  }

  Future<void> _openEditAddon(AddonModel addon) async {
    await AddonFormSheet.show(context, controller: c, existing: addon);
  }

  @override
  Widget build(BuildContext context) {
    final tabIndex = _tabController.index;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu'),
        actions: [
          IconButton.filledTonal(
            tooltip: 'Categories & Attributes',
            onPressed: () => CategoriesSheet.show(context, controller: c),
            icon: const Icon(Icons.category_outlined),
          ),
          const SizedBox(width: AppSizes.xs),
          IconButton.filledTonal(
            tooltip: 'Refresh',
            onPressed: c.loadInitialData,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: AppSizes.sm),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.restaurant_menu_rounded), text: 'Items'),
            Tab(icon: Icon(Icons.add_circle_outline_rounded), text: 'Add-ons'),
            Tab(icon: Icon(Icons.reviews_outlined), text: 'Reviews'),
          ],
        ),
      ),
      floatingActionButton: tabIndex == 2
          ? null
          : FloatingActionButton.extended(
              onPressed:
                  tabIndex == 0 ? _openCreateProduct : _openCreateAddon,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(tabIndex == 0 ? 'New Item' : 'New Add-on'),
            ),
      body: SafeArea(
        top: false,
        child: TabBarView(
          controller: _tabController,
          children: [
            ItemsTab(
              controller: c,
              scrollController: _productsScroll,
              onCreateProduct: _openCreateProduct,
              onEditProduct: _openEditProduct,
              onOpenProductDetails: _openProductDetails,
            ),
            AddonsTab(
              controller: c,
              scrollController: _addonsScroll,
              onCreateAddon: _openCreateAddon,
              onEditAddon: _openEditAddon,
            ),
            ReviewsTab(
              controller: c,
              scrollController: _reviewsScroll,
            ),
          ],
        ),
      ),
    );
  }
}
