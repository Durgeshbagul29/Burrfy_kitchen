import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';

/// Mock image-picker UI. Returns true when the user picks any source.
class ImagePickerSheet {
  ImagePickerSheet._();

  static Future<bool> show(BuildContext context, String title) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      constraints:
          const BoxConstraints(maxWidth: AppSizes.authFormMaxWidth + AppSizes.xl),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSizes.md, 0, AppSizes.md, AppSizes.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                    left: AppSizes.sm, bottom: AppSizes.sm),
                child: Text(title,
                    style: Theme.of(ctx)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take a photo'),
                onTap: () => Navigator.of(ctx).pop(true),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                onTap: () => Navigator.of(ctx).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
    return result ?? false;
  }
}
