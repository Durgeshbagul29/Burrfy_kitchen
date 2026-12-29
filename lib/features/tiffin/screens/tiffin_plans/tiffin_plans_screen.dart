import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import '../../controllers/tiffin_controller.dart';
import '../../models/tiffin_plan_model.dart';
import 'widgets/tiffin_plan_card.dart';
import 'widgets/tiffin_plan_form_sheet.dart';
import 'widgets/tiffin_plans_shimmer.dart';

class TiffinPlansScreen extends StatefulWidget {
  const TiffinPlansScreen({super.key});

  @override
  State<TiffinPlansScreen> createState() => _TiffinPlansScreenState();
}

class _TiffinPlansScreenState extends State<TiffinPlansScreen> {
  late final TiffinController c;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    c = Get.find<TiffinController>();
    _scrollController = ScrollController()..addListener(_onScroll);
    final args = Get.arguments;
    final initialPlanId = args is Map
        ? int.tryParse(args['plan_id']?.toString() ?? '')
        : int.tryParse(args?.toString() ?? '');
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.wait<void>([
        c.loadDurations(),
        c.loadPlans(),
      ]);
      if (initialPlanId != null && mounted) {
        final plan = await c.fetchPlanDetails(initialPlanId);
        if (plan != null && mounted) {
          await TiffinPlanFormSheet.show(
            context,
            controller: c,
            existing: plan,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 250) {
      c.loadMorePlans();
    }
  }

  Future<void> _openCreate() async {
    if (c.durations.isEmpty) await c.loadDurations();
    if (!mounted) return;
    await TiffinPlanFormSheet.show(context, controller: c);
  }

  Future<void> _openEdit(TiffinPlanModel plan) async {
    if (c.durations.isEmpty) await c.loadDurations();
    final fresh = await c.fetchPlanDetails(plan.id) ?? plan;
    if (!mounted) return;
    await TiffinPlanFormSheet.show(context, controller: c, existing: fresh);
  }

  @override
  Widget build(BuildContext context) {
    final pad = ResponsiveHelper.isMobile(context) ? AppSizes.md : AppSizes.lg;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiffin Plans'),
        actions: [
          IconButton.filledTonal(
            tooltip: 'Refresh',
            onPressed: () {
              c.loadDurations();
              c.loadPlans();
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: AppSizes.sm),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Plan'),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: c.loadPlans,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(pad),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxContentWidth,
                ),
                child: Obx(() {
                  if (c.isPlansLoading.value) {
                    return const TiffinPlansShimmer();
                  }
                  final error = c.plansError.value;
                  if (error != null && c.plans.isEmpty) {
                    return AppEmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'Could not load plans',
                      message: error,
                      action: AppButton(
                        label: 'Retry',
                        icon: Icons.refresh_rounded,
                        onPressed: c.loadPlans,
                      ),
                    );
                  }
                  if (c.plans.isEmpty) {
                    return AppEmptyState(
                      icon: Icons.restaurant_menu_outlined,
                      title: 'No tiffin plans yet',
                      message: 'Create your first tiffin plan to get started.',
                      action: AppButton(
                        label: 'Create Plan',
                        icon: Icons.add_rounded,
                        onPressed: _openCreate,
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
                          for (final p in c.plans)
                            TiffinPlanCard(
                              plan: p,
                              durations: c.durations,
                              onEdit: () => _openEdit(p),
                              onDelete: () => c.deletePlan(p),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.md),
                      if (c.isPlansLoadingMore.value)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: AppSizes.md),
                          child: Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.8,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        )
                      else if (c.hasMorePlans.value)
                        Center(
                          child: TextButton.icon(
                            onPressed: c.loadMorePlans,
                            icon: const Icon(Icons.expand_more_rounded),
                            label: Text(
                              'Load more plans (${c.plans.length}/${c.totalPlans.value})',
                            ),
                          ),
                        )
                      else if (c.plans.isNotEmpty)
                        Center(
                          child: Text(
                            'Showing all ${c.plans.length} plan${c.plans.length == 1 ? '' : 's'}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                      const SizedBox(height: AppSizes.xl * 2),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
