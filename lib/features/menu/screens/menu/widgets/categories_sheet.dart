import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';
import '../../../controllers/menu_controller.dart';
import '../../../models/category_model.dart';

class CategoriesSheet extends StatefulWidget {
  const CategoriesSheet({
    super.key,
    required this.controller,
  });

  final KitchenMenuController controller;

  static Future<void> show(
    BuildContext context, {
    required KitchenMenuController controller,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.borderRadiusXl),
        ),
      ),
      builder: (_) => CategoriesSheet(controller: controller),
    );
  }

  @override
  State<CategoriesSheet> createState() => _CategoriesSheetState();
}

class _CategoriesSheetState extends State<CategoriesSheet> {
  final _searchCtrl = TextEditingController();
  final _expanded = <int>{};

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
    setState(() => _expanded.add(cat.id));
    await widget.controller.fetchCategoryChildren(cat.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.lg,
            AppSizes.sm + AppSizes.xs,
            AppSizes.lg,
            AppSizes.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSizes.sm),
                  decoration: BoxDecoration(
                    color: theme.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Categories & Attributes',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.sm),
              AppTextField(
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
              const SizedBox(height: AppSizes.md),
              Flexible(
                child: Obx(() {
                  final cats = widget.controller.categories;
                  final attrs = widget.controller.attributes;
                  if (widget.controller.isCategoriesLoading.value &&
                      cats.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSizes.lg),
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    );
                  }
                  if (cats.isEmpty) {
                    return const AppEmptyState(
                      icon: Icons.category_outlined,
                      title: 'No categories found',
                      message: 'Categories are managed by admin.',
                    );
                  }
                  return ListView(
                    shrinkWrap: true,
                    children: [
                      for (final cat in cats) ...[
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.12),
                            child: const Icon(
                              Icons.category_rounded,
                              color: AppColors.primary,
                              size: 18,
                            ),
                          ),
                          title: Text(
                            cat.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            'ID: ${cat.id} · Tap to view sub-categories',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          trailing: Icon(
                            _expanded.contains(cat.id)
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                          ),
                          onTap: () => _toggleCategory(cat),
                        ),
                        if (_expanded.contains(cat.id)) ...[
                          Padding(
                            padding: const EdgeInsets.only(
                              left: AppSizes.xl,
                              bottom: AppSizes.sm,
                            ),
                            child: Builder(
                              builder: (_) {
                                final children = widget
                                        .controller.categoryChildren[cat.id] ??
                                    const <CategoryModel>[];
                                if (children.isEmpty) {
                                  return Text(
                                    'No sub-categories',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  );
                                }
                                return Wrap(
                                  spacing: AppSizes.xs,
                                  runSpacing: AppSizes.xs,
                                  children: [
                                    for (final child in children)
                                      ActionChip(
                                        label: Text(child.name),
                                        onPressed: () {
                                          widget.controller.setCategoryFilter(
                                            child.id.toString(),
                                          );
                                          Navigator.of(context).pop();
                                        },
                                      ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                        const Divider(height: 1),
                      ],
                      if (attrs.isNotEmpty) ...[
                        const SizedBox(height: AppSizes.md),
                        Text(
                          'Available Attributes',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSizes.sm),
                        Wrap(
                          spacing: AppSizes.xs,
                          runSpacing: AppSizes.xs,
                          children: [
                            for (final a in attrs)
                              Chip(
                                label: Text(a.name),
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                      ],
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
