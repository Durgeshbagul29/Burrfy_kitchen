import 'dart:io';

import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/profile/models/restaurant_profile.dart';
import '../../profile/widgets/profile_visuals.dart';
import 'image_picker_sheet.dart';

class EditShopBrandingSection extends StatelessWidget {
  const EditShopBrandingSection({
    super.key,
    required this.profile,
    required this.selectedLogoPath,
    required this.selectedCoverPath,
    required this.onLogoChanged,
    required this.onCoverChanged,
  });

  final RestaurantProfile profile;
  final String? selectedLogoPath;
  final String? selectedCoverPath;
  final ValueChanged<String?> onLogoChanged;
  final ValueChanged<String?> onCoverChanged;

  Future<void> _pickCover(BuildContext context) async {
    final path = await ImagePickerSheet.pickImage(
      context,
      title: 'Update Cover Photo',
      maxWidth: 1600,
      maxHeight: 900,
    );
    if (path != null) {
      onCoverChanged(path);
    }
  }

  Future<void> _pickLogo(BuildContext context) async {
    final path = await ImagePickerSheet.pickImage(
      context,
      title: 'Update Shop Logo',
      maxWidth: 800,
      maxHeight: 800,
    );
    if (path != null) {
      onLogoChanged(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const logoSize = AppSizes.xl * 2 + 8;

    return AppSection(
      title: 'Shop Branding',
      icon: Icons.image_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Cover Photo
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.borderRadiusLg),
                child: AspectRatio(
                  aspectRatio: 2 / 1,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (selectedCoverPath != null)
                        Image.file(
                          File(selectedCoverPath!),
                          fit: BoxFit.cover,
                        )
                      else
                        CoverBanner(
                          variant: profile.coverVariant,
                          imageUrl: profile.coverPhotoUrl,
                        ),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _pickCover(context),
                        ),
                      ),
                      Positioned(
                        top: AppSizes.sm,
                        right: AppSizes.sm,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (selectedCoverPath != null) ...[
                              _OverlayActionButton(
                                icon: Icons.close_rounded,
                                tooltip: 'Undo cover change',
                                onTap: () => onCoverChanged(null),
                              ),
                              const SizedBox(width: AppSizes.xs),
                            ],
                            _OverlayActionButton(
                              icon: Icons.photo_camera_outlined,
                              label: 'Cover',
                              tooltip: 'Change cover photo',
                              onTap: () => _pickCover(context),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Overlapping Logo
              Positioned(
                left: AppSizes.md,
                bottom: -(logoSize / 2),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    GestureDetector(
                      onTap: () => _pickLogo(context),
                      child: selectedLogoPath != null
                          ? Container(
                              width: logoSize,
                              height: logoSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: theme.cardColor,
                                  width: AppSizes.xs,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.12),
                                    blurRadius: AppSizes.sm,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Image.file(
                                  File(selectedLogoPath!),
                                  width: logoSize,
                                  height: logoSize,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            )
                          : LogoAvatar(
                              variant: profile.logoVariant,
                              imageUrl: profile.logoUrl,
                              size: logoSize,
                            ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: () => _pickLogo(context),
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.cardColor,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: logoSize / 2 + AppSizes.sm),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      (selectedLogoPath != null || selectedCoverPath != null)
                          ? 'New image selected â€” tap Save Changes to upload.'
                          : 'Tap cover photo or logo to update.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: (selectedLogoPath != null ||
                                selectedCoverPath != null)
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (selectedLogoPath != null)
                TextButton.icon(
                  onPressed: () => onLogoChanged(null),
                  icon: const Icon(Icons.undo_rounded, size: 16),
                  label: const Text('Reset Logo'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverlayActionButton extends StatelessWidget {
  const _OverlayActionButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.label,
  });

  final IconData icon;
  final String? label;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(AppSizes.borderRadiusLg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.borderRadiusLg),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: label != null ? AppSizes.sm + 2 : AppSizes.xs + 2,
              vertical: AppSizes.xs + 2,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 16),
                if (label != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    label!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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
