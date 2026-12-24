import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/profile/models/restaurant_profile.dart';
import 'kyc_document_viewer_page.dart';

class KycDetailsSection extends StatelessWidget {
  const KycDetailsSection({super.key, required this.profile});

  final RestaurantProfile profile;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Compliance & KYC',
      icon: Icons.verified_user_outlined,
      child: Column(
        children: [
          if (profile.foodLicenceNo != null)
            InfoRow(label: 'Food Licence No.', value: profile.foodLicenceNo!),
          if (profile.gstNo != null)
            InfoRow(label: 'GST No.', value: profile.gstNo!),
          if (profile.aadharNumber != null)
            InfoRow(label: 'Aadhar No.', value: profile.aadharNumber!),
          if (profile.foodLicenseDocumentUrl != null ||
              profile.aadharFrontImageUrl != null ||
              profile.aadharBackImageUrl != null) ...[
            const Divider(height: AppSizes.md),
            if (profile.foodLicenseDocumentUrl != null)
              KycDocTile(
                title: 'Food License Document',
                url: profile.foodLicenseDocumentUrl!,
              ),
            if (profile.aadharFrontImageUrl != null)
              KycDocTile(
                title: 'Aadhar Front Image',
                url: profile.aadharFrontImageUrl!,
              ),
            if (profile.aadharBackImageUrl != null)
              KycDocTile(
                title: 'Aadhar Back Image',
                url: profile.aadharBackImageUrl!,
              ),
          ],
        ],
      ),
    );
  }
}

class KycDocTile extends StatelessWidget {
  const KycDocTile({super.key, required this.title, required this.url});

  final String title;
  final String url;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: const Icon(Icons.description_outlined, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: TextButton.icon(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              fullscreenDialog: true,
              builder: (_) => KycDocumentFullScreenPage(
                title: title,
                url: url,
              ),
            ),
          );
        },
        icon: const Icon(Icons.open_in_full_rounded, size: AppSizes.iconSm),
        label: const Text('View'),
      ),
    );
  }
}
