import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_confirmation_dialog.dart';
import 'package:burrfy_kitchen/core/widgets/app_snackbar.dart';

/// Real image-picker bottom sheet with runtime permission handling and
/// basic format/size validation. Returns the selected local file path or null.
class ImagePickerSheet {
  ImagePickerSheet._();

  static const int defaultMaxBytes = 2 * 1024 * 1024;
  static const List<String> _allowedExtensions = ['jpg', 'jpeg', 'png'];
  static final ImagePicker _picker = ImagePicker();

  static Future<String?> pickImage(
    BuildContext context, {
    required String title,
    int maxBytes = defaultMaxBytes,
    double maxWidth = 1600,
    double maxHeight = 1600,
    int imageQuality = 85,
  }) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      constraints: const BoxConstraints(
        maxWidth: AppSizes.authFormMaxWidth + AppSizes.xl,
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.md,
            0,
            AppSizes.md,
            AppSizes.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: AppSizes.sm,
                  bottom: AppSizes.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'JPG or PNG, max ${(maxBytes / (1024 * 1024)).toStringAsFixed(0)}MB',
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take a photo'),
                onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null || !context.mounted) return null;

    final granted = await _ensurePermission(source);
    if (!granted || !context.mounted) return null;

    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        imageQuality: imageQuality,
      );
      if (file == null) return null;

      final ext = file.path.split('.').last.toLowerCase();
      if (!_allowedExtensions.contains(ext)) {
        AppSnackbar.error(
          'Unsupported format',
          'Please select a JPG, JPEG, or PNG image.',
        );
        return null;
      }

      final bytes = await file.length();
      if (bytes > maxBytes) {
        final mb = (maxBytes / (1024 * 1024)).toStringAsFixed(0);
        AppSnackbar.error(
          'Image too large',
          'Please choose an image smaller than ${mb}MB.',
        );
        return null;
      }

      return file.path;
    } catch (_) {
      AppSnackbar.error(
        'Could not pick image',
        'Please check camera/gallery permissions and try again.',
      );
      return null;
    }
  }

  static Future<bool> _ensurePermission(ImageSource source) async {
    Permission permission;
    String label;

    if (source == ImageSource.camera) {
      permission = Permission.camera;
      label = 'Camera';
    } else if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      permission = androidInfo.version.sdkInt >= 33
          ? Permission.photos
          : Permission.storage;
      label = 'Gallery / Photos';
    } else {
      permission = Permission.photos;
      label = 'Photos';
    }

    var status = await permission.status;
    if (status.isGranted || status.isLimited) return true;

    status = await permission.request();
    if (status.isGranted || status.isLimited) return true;

    if (status.isPermanentlyDenied) {
      final open = await AppConfirmationDialog.show(
        title: '$label permission required',
        message:
            'Please allow $label access in app settings to select an image.',
        confirmText: 'Open Settings',
      );
      if (open) {
        await openAppSettings();
      }
    }
    return false;
  }
}
