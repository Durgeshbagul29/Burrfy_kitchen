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
import 'tabs/items/product_form_screen.dart';
import 'tabs/items/widgets/product_details_sheet.dart';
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
  late final ValueNotifier<int> _tabIndexNotifier;
  late final ScrollController _productsScroll;
  late final ScrollController _addonsScroll;
  late final ScrollController _reviewsScroll;

  @override
  void initState() {
    super.initState();
    c = Get.find<KitchenMenuController>();
    _tabIndexNotifier = ValueNotifier<int>(0);
    _tabController = TabController(
      length: 3,
      vsync: this,
      animationDuration: const Duration(milliseconds: 300),
    )..addListener(_onTabChanged);
    _productsScroll = ScrollController()..addListener(_onProductsScroll);
    _addonsScroll = ScrollController()..addListener(_onAddonsScroll);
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(62),
          child: RepaintBoundary(
            child: _ModernMenuTabBar(
              controller: _tabController,
              menuController: c,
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
            child: tabIndex == 2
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
            _KeepAliveTab(
              child: ItemsTab(
                controller: c,
                scrollController: _productsScroll,
                onCreateProduct: _openCreateProduct,
                onEditProduct: _openEditProduct,
                onOpenProductDetails: _openProductDetails,
              ),
            ),
            _KeepAliveTab(
              child: AddonsTab(
                controller: c,
                scrollController: _addonsScroll,
                onCreateAddon: _openCreateAddon,
                onEditAddon: _openEditAddon,
              ),
            ),
            _KeepAliveTab(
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

class _KeepAliveTab extends StatefulWidget {
  const _KeepAliveTab({required this.child});

  final Widget child;

  @override
  State<_KeepAliveTab> createState() => _KeepAliveTabState();
}

class _KeepAliveTabState extends State<_KeepAliveTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class _ModernMenuTabBar extends StatelessWidget {
  const _ModernMenuTabBar({
    required this.controller,
    required this.menuController,
  });

  final TabController controller;
  final KitchenMenuController menuController;

  static const _tabs = <({IconData icon, String label})>[
    (icon: Icons.restaurant_menu_rounded, label: 'Items'),
    (icon: Icons.add_circle_outline_rounded, label: 'Add-ons'),
    (icon: Icons.star_outline_rounded, label: 'Reviews'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final trackColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.045);
    final borderColor = theme.dividerColor.withValues(alpha: isDark ? 0.5 : 0.7);
    final animation = controller.animation!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.md,
        AppSizes.xs,
        AppSizes.md,
        AppSizes.sm + 2,
      ),
      child: Container(
        height: 48,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: trackColor,
          borderRadius: BorderRadius.circular(AppSizes.borderRadiusXl),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Obx(() {
          final counts = <int>[
            menuController.totalProducts.value,
            menuController.totalAddons.value,
            menuController.totalReviews.value,
          ];

          return LayoutBuilder(
            builder: (context, constraints) {
              final tabWidth = constraints.maxWidth / _tabs.length;

              return AnimatedBuilder(
                animation: animation,
                builder: (context, _) {
                  final animValue = animation.value.clamp(
                    0.0,
                    (_tabs.length - 1).toDouble(),
                  );

                  return Stack(
                    children: [
                      // Smoothly sliding orange gradient pill indicator
                      Positioned(
                        top: 0,
                        bottom: 0,
                        left: animValue * tabWidth,
                        width: tabWidth,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFFF9A44),
                                AppColors.primary,
                                AppColors.primaryDark,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(
                              AppSizes.borderRadiusLg - 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(
                                  alpha: isDark ? 0.40 : 0.32,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Tab items with continuous color interpolation
                      Row(
                        children: List.generate(_tabs.length, (index) {
                          final progress =
                              (1.0 - (animValue - index).abs()).clamp(0.0, 1.0);
                          final tab = _tabs[index];

                          return Expanded(
                            child: _ModernTabItem(
                              icon: tab.icon,
                              label: tab.label,
                              count: counts[index],
                              progress: progress,
                              onTap: () => controller.animateTo(
                                index,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOutCubic,
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  );
                },
              );
            },
          );
        }),
      ),
    );
  }
}

class _ModernTabItem extends StatelessWidget {
  const _ModernTabItem({
    required this.icon,
    required this.label,
    required this.count,
    required this.progress,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inactiveColor = isDark ? Colors.white60 : AppColors.textSecondary;
    final fgColor = Color.lerp(inactiveColor, Colors.white, progress)!;

    final inactiveBadgeBg = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);
    final activeBadgeBg = Colors.white.withValues(alpha: 0.24);
    final badgeBg = Color.lerp(inactiveBadgeBg, activeBadgeBg, progress)!;

    final fontWeight = progress > 0.5 ? FontWeight.w700 : FontWeight.w600;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 17, color: fgColor),
                const SizedBox(width: 5),
                Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: fontWeight,
                    letterSpacing: -0.1,
                    color: fgColor,
                  ),
                ),
                if (count > 0) ...[
                  const SizedBox(width: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: fgColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
