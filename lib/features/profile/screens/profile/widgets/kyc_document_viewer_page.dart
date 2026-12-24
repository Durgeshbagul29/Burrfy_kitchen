import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdfrx/pdfrx.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_shimmer.dart';
import '../../../controllers/profile_controller.dart';
import 'package:burrfy_kitchen/features/profile/models/kyc_document_data.dart';

class KycDocumentFullScreenPage extends StatefulWidget {
  const KycDocumentFullScreenPage({
    super.key,
    required this.title,
    required this.url,
  });

  final String title;
  final String url;

  @override
  State<KycDocumentFullScreenPage> createState() =>
      _KycDocumentFullScreenPageState();
}

class _KycDocumentFullScreenPageState extends State<KycDocumentFullScreenPage> {
  final _controller = Get.find<ProfileController>();
  late final Future<KycDocumentData> _future =
      _controller.fetchKycDocument(widget.url);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<KycDocumentData>(
      future: _future,
      builder: (context, snapshot) {
        final doc = snapshot.data;
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.title),
            actions: [
              if (doc != null)
                Obx(
                  () => IconButton(
                    tooltip: 'Download to internal storage',
                    onPressed: _controller.isDownloadingDoc.value
                        ? null
                        : () => _controller.downloadKycDocument(
                              title: widget.title,
                              doc: doc,
                            ),
                    icon: _controller.isDownloadingDoc.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.download_rounded),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: Builder(
              builder: (context) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSizes.md),
                    child: AppShimmer(
                      height: double.infinity,
                      width: double.infinity,
                    ),
                  );
                }
                if (snapshot.hasError || doc == null) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 48,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: AppSizes.sm),
                        Text(
                          'Could not load document.',
                          style: theme.textTheme.bodyLarge
                              ?.copyWith(color: AppColors.error),
                        ),
                      ],
                    ),
                  );
                }
                if (doc.isPdf) {
                  return PdfViewer.data(
                    doc.bytes,
                    sourceName: '${widget.title}.pdf',
                  );
                }
                if (doc.isImage) {
                  return SizedBox.expand(
                    child: InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 5,
                      child: Image.memory(
                        doc.bytes,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                }
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.insert_drive_file_outlined,
                        size: 48,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Text(
                        'Format: ${doc.contentType.isEmpty ? 'Unknown' : doc.contentType}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSizes.md),
                      Obx(
                        () => AppButton(
                          label: 'Download File',
                          icon: Icons.download_rounded,
                          isLoading: _controller.isDownloadingDoc.value,
                          onPressed: () => _controller.downloadKycDocument(
                            title: widget.title,
                            doc: doc,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
