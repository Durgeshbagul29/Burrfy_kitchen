import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import '../../controllers/menu_controller.dart';
import '../../models/addon_model.dart';
import '../../models/product_model.dart';
import 'tabs/addons/addons_tab.dart';
import 'tabs/addons/widgets/addon_form_sheet.dart';
import 'tabs/categories/categories_tab.dart';
import 'tabs/items/items_tab.dart';
import 'tabs/items/product_form_screen.dart';
import 'tabs/items/widgets/product_details_sheet.dart';
import 'tabs/reviews/reviews_tab.dart';
import 'widgets/keep_alive_tab.dart';
import 'widgets/modern_menu_tab_bar.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  late final KitchenMenuController c;
  late final TabController _tabController;
  late final ValueNotifier<int> _tabIndexNotifier;
  late final ScrollController _productsScroll;
  late final ScrollController _addonsScroll;
  late final ScrollController _categoriesScroll;
  late final ScrollController _reviewsScroll;

  @override
  void initState() {
    super.initState();
    c = Get.find<KitchenMenuController>();
    _tabIndexNotifier = ValueNotifier<int>(0);
    _tabController = TabController(
      length: 4,
      vsync: this,
      animationDuration: const Duration(milliseconds: 300),
    )..addListener(_onTabChanged);
    _productsScroll = ScrollController()..addListener(_onProductsScroll);
    _addonsScroll = ScrollController()..addListener(_onAddonsScroll);
    _categoriesScroll = ScrollController();
    _reviewsScroll = ScrollController()..addListener(_onReviewsScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      c.loadInitialData();
    });
  }

  void _onTabChanged() {
    if (_tabIndexNotifier.value != _tabController.index) {
      _tabIndexNotifier.value = _tabController.index;
    }
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    _tabIndexNotifier.dispose();
    _productsScroll
      ..removeListener(_onProductsScroll)
      ..dispose();
    _addonsScroll
      ..removeListener(_onAddonsScroll)
      ..dispose();
    _categoriesScroll.dispose();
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
    await ProductFormScreen.open(context, controller: c);
  }

  Future<void> _openEditProduct(ProductModel product) async {
    if (c.categories.isEmpty) await c.loadCategories();
    final fresh = await c.fetchProductDetails(product.id) ?? product;
    if (!mounted) return;
    await ProductFormScreen.open(context, controller: c, existing: fresh);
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
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text('Menu'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(62),
          child: RepaintBoundary(
            child: ModernMenuTabBar(
              controller: _tabController,
            ),
          ),
        ),
      ),
      floatingActionButton: ValueListenableBuilder<int>(
        valueListenable: _tabIndexNotifier,
        builder: (context, tabIndex, _) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale:
                  CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: tabIndex >= 2
                ? const SizedBox.shrink(key: ValueKey('fab_none'))
                : FloatingActionButton.extended(
                    key: ValueKey('fab_$tabIndex'),
                    onPressed:
                        tabIndex == 0 ? _openCreateProduct : _openCreateAddon,
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(tabIndex == 0 ? 'New Item' : 'New Add-on'),
                  ),
          );
        },
      ),
      body: SafeArea(
        top: false,
        child: TabBarView(
          controller: _tabController,
          physics: const BouncingScrollPhysics(
            parent: PageScrollPhysics(),
          ),
          children: [
            KeepAliveTab(
              child: ItemsTab(
                controller: c,
                scrollController: _productsScroll,
                onCreateProduct: _openCreateProduct,
                onEditProduct: _openEditProduct,
                onOpenProductDetails: _openProductDetails,
              ),
            ),
            KeepAliveTab(
              child: AddonsTab(
                controller: c,
                scrollController: _addonsScroll,
                onCreateAddon: _openCreateAddon,
                onEditAddon: _openEditAddon,
              ),
            ),
            KeepAliveTab(
              child: CategoriesTab(
                controller: c,
                scrollController: _categoriesScroll,
                onFilterApplied: () => _tabController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOutCubic,
                ),
              ),
            ),
            KeepAliveTab(
              child: ReviewsTab(
                controller: c,
                scrollController: _reviewsScroll,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
