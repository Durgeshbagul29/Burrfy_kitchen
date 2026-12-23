import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';

class MenuPaginationFooter extends StatelessWidget {
  const MenuPaginationFooter({
    super.key,
    required this.isLoadingMore,
    required this.hasMore,
    required this.count,
    required this.total,
    required this.noun,
    required this.onLoadMore,
  });

  final bool isLoadingMore;
  final bool hasMore;
  final int count;
  final int total;
  final String noun;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return const Padding(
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
      );
    }
    if (hasMore) {
      return Center(
        child: TextButton.icon(
          onPressed: onLoadMore,
          icon: const Icon(Icons.expand_more_rounded),
          label: Text('Load more ${noun}s ($count/$total)'),
        ),
      );
    }
    if (count > 0) {
      return Center(
        child: Text(
          'Showing all $count $noun${count == 1 ? '' : 's'}',
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: AppColors.textSecondary),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
