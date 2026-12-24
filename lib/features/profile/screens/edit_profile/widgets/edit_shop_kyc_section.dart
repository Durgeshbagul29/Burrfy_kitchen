import 'dart:io';

import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';
import 'package:burrfy_kitchen/features/profile/models/restaurant_profile.dart';
import '../../profile/widgets/kyc_document_viewer_page.dart';
import 'image_picker_sheet.dart';

class EditShopKycSection extends StatelessWidget {
  const EditShopKycSection({
    super.key,
    required this.profile,
    required this.foodLicenceController,
    required this.gstNoController,
    required this.aadharController,
    required this.selectedFoodLicenseDocPath,
    required this.selectedAadharFrontPath,
    required this.selectedAadharBackPath,
    required this.onFoodLicenseDocChanged,
    required this.onAadharFrontChanged,
    required this.onAadharBackChanged,
  });

  final RestaurantProfile profile;
  final TextEditingController foodLicenceController;
  final TextEditingController gstNoController;
  final TextEditingController aadharController;
  final String? selectedFoodLicenseDocPath;
  final String? selectedAadharFrontPath;
  final String? selectedAadharBackPath;
  final ValueChanged<String?> onFoodLicenseDocChanged;
  final ValueChanged<String?> onAadharFrontChanged;
  final ValueChanged<String?> onAadharBackChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppSection(
      title: 'KYC & Compliance',
      icon: Icons.verified_user_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Food Licence No.',
            controller: foodLicenceController,
          ),
          const SizedBox(height: AppSizes.borderRadiusXl),
          AppTextField(
            label: 'GST No.',
            controller: gstNoController,
          ),
          const SizedBox(height: AppSizes.borderRadiusXl),
          AppTextField(
            label: 'Aadhar Number',
            controller: aadharController,
            keyboardType: TextInputType.number,
          ),
          const Divider(height: AppSizes.lg),
          Text(
            'KYC Documents',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            'Upload clear JPG or PNG images (max 2MB each).',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSizes.sm + AppSizes.xs),
          _KycUploadTile(
            title: 'Food License Document',
            remoteUrl: profile.foodLicenseDocumentUrl,
            localPath: selectedFoodLicenseDocPath,
            onPicked: onFoodLicenseDocChanged,
          ),
          const SizedBox(height: AppSizes.sm),
          _KycUploadTile(
            title: 'Aadhar Front Image',
            remoteUrl: profile.aadharFrontImageUrl,
            localPath: selectedAadharFrontPath,
            onPicked: onAadharFrontChanged,
          ),
          const SizedBox(height: AppSizes.sm),
          _KycUploadTile(
            title: 'Aadhar Back Image',
            remoteUrl: profile.aadharBackImageUrl,
            localPath: selectedAadharBackPath,
            onPicked: onAadharBackChanged,
          ),
        ],
      ),
    );
  }
}

class _KycUploadTile extends StatelessWidget {
  const _KycUploadTile({
    required this.title,
    required this.remoteUrl,
    required this.localPath,
    required this.onPicked,
  });

  final String title;
  final String? remoteUrl;
  final String? localPath;
  final ValueChanged<String?> onPicked;

  String _fileName(String path) => path.split(RegExp(r'[/\\]')).last;

  Future<void> _pick(BuildContext context) async {
    final path = await ImagePickerSheet.pickImage(
      context,
      title: 'Upload $title',
    );
    if (path != null) {
      onPicked(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasLocal = localPath != null && localPath!.trim().isNotEmpty;
    final hasRemote = remoteUrl != null && remoteUrl!.trim().isNotEmpty;

    final statusText = hasLocal
        ? 'Selected: ${_fileName(localPath!)}'
        : (hasRemote ? 'Uploaded' : 'Not uploaded yet');
    final statusColor = hasLocal
        ? AppColors.primary
        : (hasRemote ? AppColors.success : AppColors.textSecondary);

    return Container(
      padding: const EdgeInsets.all(AppSizes.sm + AppSizes.xs),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
        border: Border.all(
          color: hasLocal
              ? AppColors.primary.withValues(alpha: 0.6)
              : theme.dividerColor,
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.borderRadiusSm),
            child: hasLocal
                ? Image.file(
                    File(localPath!),
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: 48,
                    height: 48,
                    color: hasRemote
                        ? AppColors.success.withValues(alpha: 0.12)
                        : AppColors.primary.withValues(alpha: 0.08),
                    child: Icon(
                      hasRemote
                          ? Icons.description_outlined
                          : Icons.upload_file_outlined,
                      color: hasRemote ? AppColors.success : AppColors.primary,
                    ),
                  ),
          ),
          const SizedBox(width: AppSizes.sm + AppSizes.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  statusText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: statusColor,
                    fontWeight: hasLocal ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
          if (hasRemote && !hasLocal)
            IconButton(
              tooltip: 'View current document',
              icon: const Icon(Icons.visibility_outlined, size: 20),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    fullscreenDialog: true,
                    builder: (_) => KycDocumentFullScreenPage(
                      title: title,
                      url: remoteUrl!,
                    ),
                  ),
                );
              },
            ),
          if (hasLocal)
            IconButton(
              tooltip: 'Remove selected file',
              icon: const Icon(Icons.close_rounded, size: 20),
              onPressed: () => onPicked(null),
            ),
          TextButton(
            onPressed: () => _pick(context),
            child: Text(hasLocal || hasRemote ? 'Replace' : 'Upload'),
          ),
        ],
      ),
    );
  }
}
