import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';
import '../../../../controllers/menu_controller.dart';
import '../../../../models/category_model.dart';
import 'widgets/category_card.dart';

class CategoriesTab extends StatefulWidget {
  const CategoriesTab({
    super.key,
    required this.controller,
    required this.scrollController,
    this.onFilterApplied,
  });

  final KitchenMenuController controller;
  final ScrollController scrollController;
  final VoidCallback? onFilterApplied;

  @override
  State<CategoriesTab> createState() => _CategoriesTabState();
}

class _CategoriesTabState extends State<CategoriesTab> {
  final _searchCtrl = TextEditingController();
  final _expanded = <int>{};
  final _loadingChildren = <int>{};

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleCategory(CategoryModel cat) async {
    if (_expanded.contains(cat.id)) {
      setState(() => _expanded.remove(cat.id));
      return;
    }
    setState(() {
      _expanded.add(cat.id);
      _loadingChildren.add(cat.id);
    });
    try {
      await widget.controller.fetchCategoryChildren(cat.id);
    } finally {
      if (mounted) {
        setState(() => _loadingChildren.remove(cat.id));
      }
    }
  }

  Future<void> _onRefresh() async {
    await Future.wait<void>([
      widget.controller.loadCategories(
        search: _searchCtrl.text.trim().isEmpty
            ? null
            : _searchCtrl.text.trim(),
      ),
      widget.controller.loadAttributes(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _onRefresh,
      child: CustomScrollView(
        controller: widget.scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.md,
                AppSizes.md,
                AppSizes.md,
                AppSizes.sm,
              ),
              child: AppTextField(
                controller: _searchCtrl,
                label: 'Search categories',
                hint: 'Filter by keyword...',
                prefixIcon: Icons.search_rounded,
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                          widget.controller.loadCategories();
                        },
                      )
                    : null,
                onChanged: (v) {
                  setState(() {});
                  widget.controller.loadCategories(search: v);
                },
              ),
            ),
          ),
          Obx(() {
            final cats = widget.controller.categories;
            final attrs = widget.controller.attributes;

            if (widget.controller.isCategoriesLoading.value && cats.isEmpty) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              );
            }

            if (cats.isEmpty) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.lg),
                  child: AppEmptyState(
                    icon: Icons.category_outlined,
                    title: 'No categories found',
                    message: 'Categories are managed by admin.',
                  ),
                ),
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.md,
                AppSizes.xs,
                AppSizes.md,
                AppSizes.xl,
              ),
              sliver: SliverList.list(
                children: [
                  for (final cat in cats) ...[
                    CategoryCard(
                      category: cat,
                      isExpanded: _expanded.contains(cat.id),
                      isLoadingChildren: _loadingChildren.contains(cat.id),
                      children: widget.controller.categoryChildren[cat.id] ??
                          const <CategoryModel>[],
                      onToggle: () => _toggleCategory(cat),
                      onSelectCategory: (id) {
                        widget.controller.setCategoryFilter(id.toString());
                        widget.onFilterApplied?.call();
                      },
                    ),
                    const SizedBox(height: AppSizes.sm),
                  ],
                  if (attrs.isNotEmpty) ...[
                    const SizedBox(height: AppSizes.md),
                    Row(
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSizes.xs + 2),
                        Text(
                          'Available Attributes',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.sm),
                    Container(
                      padding: const EdgeInsets.all(AppSizes.md),
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius:
                            BorderRadius.circular(AppSizes.cardRadiusMd),
                        border: Border.all(
                          color: theme.dividerColor
                              .withValues(alpha: isDark ? 0.5 : 0.7),
                        ),
                      ),
                      child: Wrap(
                        spacing: AppSizes.xs + 2,
                        runSpacing: AppSizes.xs + 2,
                        children: [
                          for (final a in attrs)
                            Chip(
                              label: Text(
                                a.name,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              backgroundColor: isDark
                                  ? Colors.white.withValues(alpha: 0.06)
                                  : AppColors.primary.withValues(alpha: 0.08),
                              side: BorderSide.none,
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
