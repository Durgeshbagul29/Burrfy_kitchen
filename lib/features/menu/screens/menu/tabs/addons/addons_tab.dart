import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import '../../../../controllers/menu_controller.dart';
import '../../../../models/addon_model.dart';
import '../../widgets/menu_pagination_footer.dart';
import 'widgets/addon_card.dart';
import 'widgets/addons_shimmer.dart';

class AddonsTab extends StatelessWidget {
  const AddonsTab({
    super.key,
    required this.controller,
    required this.scrollController,
    required this.onCreateAddon,
    required this.onEditAddon,
  });

  final KitchenMenuController controller;
  final ScrollController scrollController;
  final VoidCallback onCreateAddon;
  final ValueChanged<AddonModel> onEditAddon;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final pad = ResponsiveHelper.isMobile(context) ? AppSizes.md : AppSizes.lg;

    return RefreshIndicator(
      onRefresh: c.loadAddons,
      child: SingleChildScrollView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(pad),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: Obx(() {
              if (c.isAddonsLoading.value) {
                return const AddonsShimmer();
              }
              final error = c.addonsError.value;
              if (error != null && c.addons.isEmpty) {
                return AppEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Could not load add-ons',
                  message: error,
                  action: AppButton(
                    label: 'Retry',
                    icon: Icons.refresh_rounded,
                    onPressed: c.loadAddons,
                  ),
                );
              }
              if (c.addons.isEmpty) {
                return AppEmptyState(
                  icon: Icons.add_circle_outline_rounded,
                  title: 'No add-ons yet',
                  message:
                      'Create extras like butter, chutney, or drinks for your dishes.',
                  action: AppButton(
                    label: 'Create Add-on',
                    icon: Icons.add_rounded,
                    onPressed: onCreateAddon,
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ResponsiveWrap(
                    minItemWidth: AppSizes.imgLg * 2.5,
                    maxColumns: 3,
                    children: [
                      for (final a in c.addons)
                        AddonCard(
                          addon: a,
                          onEdit: () => onEditAddon(a),
                          onToggleStatus: (v) => c.toggleAddonStatus(a, v),
                          onDelete: () => c.deleteAddon(a),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.md),
                  MenuPaginationFooter(
                    isLoadingMore: c.isAddonsLoadingMore.value,
                    hasMore: c.hasMoreAddons.value,
                    count: c.addons.length,
                    total: c.totalAddons.value,
                    noun: 'add-on',
                    onLoadMore: c.loadMoreAddons,
                  ),
                  const SizedBox(height: AppSizes.xl * 2),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}
