import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:burrfy_kitchen/core/widgets/app_confirmation_dialog.dart';
import 'package:burrfy_kitchen/core/widgets/app_snackbar.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/product_request.dart';
import '../models/product_variation.dart';
import '../models/translation_entry.dart';
import 'menu_controller.dart';

class VariationRowControllers {
  VariationRowControllers({required this.type, required this.price});

  final TextEditingController type;
  final TextEditingController price;

  void dispose() {
    type.dispose();
    price.dispose();
  }
}

/// Manages all state, validation, image picking, and submit logic for
/// creating or editing a menu product.
class ProductFormController extends GetxController {
  ProductFormController({
    required this.menuController,
    this.existing,
  });

  static const int maxImageBytes = 2 * 1024 * 1024;
  static const List<String> allowedExtensions = ['jpg', 'jpeg', 'png'];

  final KitchenMenuController menuController;
  final ProductModel? existing;

  final formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController nameCtrl;
  late final TextEditingController descCtrl;
  late final TextEditingController priceCtrl;
  late final TextEditingController qtyCtrl;
  late final TextEditingController discountCtrl;
  late final TextEditingController startCtrl;
  late final TextEditingController endCtrl;

  final categoryId = RxnInt();
  final subCategoryId = RxnInt();
  final subCategories = <CategoryModel>[].obs;
  final isSubCategoriesLoading = false.obs;
  final discountType = 'percent'.obs;
  final veg = 1.obs;
  final active = true.obs;
  final selectedAddonIds = <int>{}.obs;
  final selectedAttrIds = <int>{}.obs;
  final variationRows = <VariationRowControllers>[].obs;
  final selectedImagePath = RxnString();
  final isSaving = false.obs;

  bool get isEdit => existing != null;

  @override
  void onInit() {
    super.onInit();
    final e = existing;
    nameCtrl = TextEditingController(text: e?.name ?? '');
    descCtrl = TextEditingController(text: e?.description ?? '');
    priceCtrl = TextEditingController(
      text: e != null ? _numStr(e.price) : '',
    );
    qtyCtrl = TextEditingController(
      text: e?.foodQty != null ? '${e!.foodQty}' : '10',
    );
    discountCtrl = TextEditingController(
      text: e != null ? _numStr(e.discount) : '0',
    );
    startCtrl = TextEditingController(
      text: _formatTimeHm(e?.availableTimeStarts ?? '09:00'),
    );
    endCtrl = TextEditingController(
      text: _formatTimeHm(e?.availableTimeEnds ?? '22:00'),
    );

    categoryId.value = e?.categoryId ??
        (menuController.categories.isNotEmpty
            ? menuController.categories.first.id
            : null);
    subCategoryId.value = e?.subCategoryId;
    discountType.value = e?.discountType ?? 'percent';
    veg.value = e?.veg ?? 1;
    active.value = e?.isAvailable ?? true;
    selectedAddonIds.addAll(e?.addonIds ?? const []);
    selectedAttrIds.addAll(e?.attributeIds ?? const []);

    if (e != null) {
      for (final v in e.variations) {
        variationRows.add(
          VariationRowControllers(
            type: TextEditingController(text: v.type),
            price: TextEditingController(text: _numStr(v.price)),
          ),
        );
      }
    }

    final initialCatId = categoryId.value;
    if (initialCatId != null) {
      loadSubCategories(initialCatId, keepSelected: true);
    }
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    descCtrl.dispose();
    priceCtrl.dispose();
    qtyCtrl.dispose();
    discountCtrl.dispose();
    startCtrl.dispose();
    endCtrl.dispose();
    for (final row in variationRows) {
      row.dispose();
    }
    super.onClose();
  }

  String _formatTimeHm(String raw) {
    final parts = raw.trim().split(':');
    if (parts.length >= 2) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
    }
    return raw.trim();
  }

  String _numStr(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

  // ---------------------------------------------------------------------------
  // Field mutators
  // ---------------------------------------------------------------------------

  void selectCategory(int? id) {
    categoryId.value = id;
    if (id != null) {
      loadSubCategories(id);
    } else {
      subCategories.clear();
      subCategoryId.value = null;
    }
  }

  void selectSubCategory(int? id) => subCategoryId.value = id;

  void selectDiscountType(String type) => discountType.value = type;

  void selectVeg(int value) => veg.value = value;

  void setActive(bool value) => active.value = value;

  void toggleAddon(int id, bool selected) {
    if (selected) {
      selectedAddonIds.add(id);
    } else {
      selectedAddonIds.remove(id);
    }
  }

  void toggleAttribute(int id, bool selected) {
    if (selected) {
      selectedAttrIds.add(id);
    } else {
      selectedAttrIds.remove(id);
    }
  }

  void addVariation() {
    variationRows.add(
      VariationRowControllers(
        type: TextEditingController(),
        price: TextEditingController(),
      ),
    );
  }

  void removeVariation(int index) {
    if (index < 0 || index >= variationRows.length) return;
    variationRows[index].dispose();
    variationRows.removeAt(index);
  }

  void clearImage() => selectedImagePath.value = null;

  // ---------------------------------------------------------------------------
  // Sub-categories
  // ---------------------------------------------------------------------------

  Future<void> loadSubCategories(
    int catId, {
    bool keepSelected = false,
  }) async {
    isSubCategoriesLoading.value = true;
    try {
      final children = await menuController.fetchCategoryChildren(catId);
      subCategories.assignAll(children);
      if (!keepSelected ||
          !children.any((c) => c.id == subCategoryId.value)) {
        subCategoryId.value = null;
      }
    } finally {
      isSubCategoriesLoading.value = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Time & Image pickers
  // ---------------------------------------------------------------------------

  Future<void> pickTime(
    BuildContext context,
    TextEditingController ctrl,
  ) async {
    final parts = ctrl.text.split(':');
    final initial = TimeOfDay(
      hour: parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 9) : 9,
      minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    ctrl.text = '$hh:$mm';
  }

  Future<void> pickImage(ImageSource source) async {
    final granted = await _ensurePermission(source);
    if (!granted) return;

    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (file == null) return;

      final ext = file.path.split('.').last.toLowerCase();
      if (!allowedExtensions.contains(ext)) {
        AppSnackbar.error(
          'Unsupported format',
          'Please select a JPG, JPEG, or PNG image.',
        );
        return;
      }
      final bytes = await file.length();
      if (bytes > maxImageBytes) {
        AppSnackbar.error(
          'Image too large',
          'Please choose an image smaller than 2MB.',
        );
        return;
      }
      selectedImagePath.value = file.path;
    } catch (_) {
      AppSnackbar.error(
        'Could not pick image',
        'Please check camera/gallery permissions and try again.',
      );
    }
  }

  Future<bool> _ensurePermission(ImageSource source) async {
    Permission permission;
    String label;

    if (source == ImageSource.camera) {
      permission = Permission.camera;
      label = 'Camera';
    } else if (Platform.isAndroid) {
      final info = await DeviceInfoPlugin().androidInfo;
      permission = info.version.sdkInt >= 33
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
            'Please allow $label access in app settings to select an item image.',
        confirmText: 'Open Settings',
      );
      if (open) await openAppSettings();
      return false;
    }
    AppSnackbar.error(
      'Permission denied',
      'Please allow $label permission to pick an image.',
    );
    return false;
  }

  // ---------------------------------------------------------------------------
  // Submit
  // ---------------------------------------------------------------------------

  Future<bool> submit() async {
    if (isSaving.value) return false;
    FocusManager.instance.primaryFocus?.unfocus();

    if (!(formKey.currentState?.validate() ?? false)) return false;
    final catId = categoryId.value;
    if (catId == null) {
      AppSnackbar.error('Category required', 'Please select a category.');
      return false;
    }

    final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
    final discount = double.tryParse(discountCtrl.text.trim()) ?? 0;
    if (discountType.value == 'amount' && discount >= price) {
      AppSnackbar.error(
        'Invalid discount',
        'Discount must be strictly less than price.',
      );
      return false;
    }
    if (discountType.value == 'percent' && discount >= 100) {
      AppSnackbar.error(
        'Invalid discount',
        'Percentage discount must be less than 100%.',
      );
      return false;
    }

    final variations = <ProductVariation>[];
    for (final row in variationRows) {
      final type = row.type.text.trim();
      final p = double.tryParse(row.price.text.trim());
      if (type.isNotEmpty && p != null && p >= 0) {
        variations.add(ProductVariation(type: type, price: p));
      }
    }

    final req = ProductRequest(
      id: existing?.id,
      categoryId: catId,
      subCategoryId: subCategoryId.value,
      price: price,
      foodQty: int.tryParse(qtyCtrl.text.trim()) ?? 1,
      discount: discount,
      discountType: discountType.value,
      veg: veg.value,
      availableTimeStarts: startCtrl.text.trim(),
      availableTimeEnds: endCtrl.text.trim(),
      status: active.value ? 1 : 0,
      addonIds: selectedAddonIds.toList(),
      attributeIds: selectedAttrIds.toList(),
      variations: variations,
      translations: [
        TranslationEntry(
          locale: 'en',
          key: 'name',
          value: nameCtrl.text.trim(),
        ),
        TranslationEntry(
          locale: 'en',
          key: 'description',
          value: descCtrl.text.trim(),
        ),
      ],
      imagePath: selectedImagePath.value,
    );

    isSaving.value = true;
    try {
      return isEdit
          ? await menuController.updateProduct(existing!.id, req)
          : await menuController.createProduct(req);
    } finally {
      isSaving.value = false;
    }
  }
}
